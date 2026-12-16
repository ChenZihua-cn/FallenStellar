package core {
    import characters.CharacterAI;
    import flash.display.Sprite;
    import flash.events.Event;
    import flash.events.KeyboardEvent;

    import scenes.SchoolCampus;
    import ui.*;

    /** Input is dispatched by screen so that typing, walking and choices never share a key. */
    public final class GameEngine extends Sprite {
        private static var instance:GameEngine;
        private var manager:SceneManager;
        private var screen:String;
        private var page:Page;
        private var game:NarrativeEngine;
        private var book:SaveBook = new SaveBook();
        private var music:Chiptune = new Chiptune();
        private var bridge:ChatBridge = new ChatBridge();
        private var online:Boolean;
        private var pending:Boolean;
        private var active:String;
        private var path:Array;
        private var target:Object;
        private var frames:int;
        private var held:Object = {};
        private var origin:String;
        private var duel:EchoDuel;
        private var walkDelay:int;

        public static function getInstance():GameEngine {
            if (!instance) instance = new GameEngine();
            return instance;
        }

        public function GameEngine() {
            if (instance) throw new Error("Use GameEngine.getInstance()");
            instance = this;
        }

        public function get currentState():String { return screen; }
        public function get sceneManager():SceneManager { return manager; }

        public function initialize():void {
            if (manager) return;
            manager = SceneManager.getInstance();
            addChild(manager.container);
            for each (var room:String in StoryData.rooms) manager.registerScene(room, SchoolCampus);
            stage.addEventListener(KeyboardEvent.KEY_DOWN, keyDown);
            stage.addEventListener(KeyboardEvent.KEY_UP, function(e:KeyboardEvent):void { delete held[e.keyCode]; });
            stage.addEventListener(Event.DEACTIVATE, function(e:Event):void {
                held = {};
                if (screen == "duel" && (duel.phase == "wave" || duel.phase == "meter")) battle("back");
            });
            addEventListener(Event.ENTER_FRAME, tick);
            title();
            music.play(book.music);
        }

        private function tick(e:Event):void {
            ++frames;
            if (screen == "duel") {
                var life:int = duel.life;
                var captured:int = duel.fragments;
                var phase:String = duel.phase;
                duel.tick(horizontal(), vertical(), held[16]);
                if (duel.life < life) music.hit();
                if (captured != duel.fragments) music.select();
                if (duel.phase != phase || duel.life != life || captured != duel.fragments) EchoScene(page).refresh();
                page.tick();
                return;
            }
            if (screen != "world") {
                page.tick();
                return;
            }
            manager.update();
            if (page.inspecting) return;
            if (walkDelay > 0) --walkDelay;
            if (!walkDelay && (horizontal() || vertical())) {
                move(horizontal(), horizontal() ? 0 : vertical());
                walkDelay = held[16] ? 3 : 5;
            }
            if (path && frames % 4 == 0) {
                if (path.length) {
                    var cell:Object = path.shift();
                    game.world.step(cell.x - game.player.x, cell.y - game.player.y);
                    MapInterface(page).move();
                }
                if (!path.length) {
                    path = null;
                    if (target) interact(target);
                }
            }
        }

        private function horizontal():int {
            return (held[39] || held[68] ? 1 : 0) - (held[37] || held[65] ? 1 : 0);
        }

        private function vertical():int {
            return (held[40] || held[83] ? 1 : 0) - (held[38] || held[87] ? 1 : 0);
        }

        private function encounter():void {
            var result:String = game.echoes[game.world.room];
            if (result) {
                note("info", game.echo.name, game.echo[result == "kind" ? "return" : "mute"], "ok", "Z   返回");
                return;
            }
            duel = new EchoDuel(game.world.room);
            show("duel", new EchoScene(send, duel, game.world.room));
        }

        private function battle(action:String):void {
            var count:int = duel.options.length;
            if (action == "back") duel.back();
            else if (action == "left" || action == "right") {
                if (count) duel.cursor = (duel.cursor + count + (action == "left" ? -1 : 1)) % count;
            } else {
                duel.select(action == "ok" ? duel.cursor : int(action));
            }
            if (duel.phase == "done" && game.resolveEcho(duel.result)) book.save(game);
            if (duel.phase == "exit") {
                explore(duel.result == "kind" ? "回声已加入节目。" : duel.result ? "回声已静音。" : "你摘下了耳机。");
                duel = null;
                return;
            }
            EchoScene(page).refresh();
        }

        private function show(mode:String, content:Page):void {
            if (mode != "tuner") music.interference = 0;
            music.encounter = mode == "duel";
            if (page && page.parent == this) removeChild(page);
            path = null;
            target = null;
            screen = mode;
            page = content;
            if (mode == "map" || mode == "finale" || mode == "choice") page.navigate(/^pick:/);
            if (mode == "pause") page.navigate(/^(back|save|help|title)$/);
            if (mode == "title") page.navigate(/^(continue|new|help|album)$/);
            if (mode == "album") page.navigate(/^read:/);
            manager.container.visible = mode == "world";
            if (mode != "world") addChild(page);
            if (stage) stage.focus = null;
        }

        private function title():void {
            var snapshot:NarrativeEngine = book.load();
            var stamp:String = snapshot ? "Day " + (snapshot.day + 1) + "   " + snapshot.phase : "";
            show("title", new TitlePage(send, stamp, book.music, book.archive.length));
        }

        private function explore(note:String = ""):void {
            if (game.finale) {
                show("finale", new Broadcast(send, game));
                return;
            }
            manager.loadScene(game.world.room, {game:game, send:send, message:note, music:book.music});
            show("world", SchoolCampus(manager.currentScene).view);
        }

        private function note(mode:String, heading:String, body:String, action:String, caption:String):void {
            var p:Page = new Page(send);
            p.backdrop();
            p.header(heading, "AKITSU    /    FM 97.0");
            p.paragraph(body, 54, 203, 942, 242, 22, Page.INK, true);
            p.line(460);
            p.button(action, caption, 53, 505, 889, Page.SUN, 21, 48);
            show(mode, p);
        }

        private function prologue():void {
            var p:Page = new Page(send);
            p.backdrop("studio", "right", true);
            p.label("09 / 17    +    FM 97.0    /    PROLOGUE", 608, 58, 16, Page.SEA, 442, Page.MONO);
            p.label("停播前三天", 605, 107, 36, Page.INK, 442, Page.BOOK, 68);
            p.line(187, 608, 410);
            p.paragraph("秋津大学。接手校园电台的第一天，你就收到了广播室的拆迁通知。\n\n最后一期《星落时分》定在十九日傍晚。两张招募回执，一张夹在图书馆的旧书里，另一张录在教室的磁带上。\n\n钟楼敲了六下。\n收音机里，怎么多了一声？",
                608, 209, 427, 342, 19, Page.INK, true);
            p.button("ok", "◆   Z / Enter    去钟楼中庭", 608, 577, 423, Page.SUN, 20, 59);
            p.label("空格   显示全文       X   返回", 53, 608, 17, Page.DIM, 428);
            show("intro",p);
        }

        private function pause():void {
            var p:Page = new Page(send);
            p.backdrop(game.world.room, "left");
            p.header("暂停收听", "FM 97.0    /    PAUSED", "继续");
            p.button("back", "[ Enter ]   继续探索", 54, 190, 510, Page.SUN, 22, 52);
            p.button("save", "[ F ]   保存并继续", 54, 266, 510, Page.INK, 20);
            p.button("help", "[ H ]   操作说明", 54, 338, 510, Page.INK, 20);
            p.button("title", "[ Q ]   保存并回到标题", 54, 410, 510, Page.INK, 20);
            p.label(book.persistent ? "已开启本地存档" : "存储受限，进度只在本次运行中保留。", 54, 566, 18, Page.DIM);
            show("pause", p);
        }

        private function move(dx:int, dy:int):void {
            path = null;
            if (game.world.step(dx, dy)) MapInterface(page).move();
            else {
                var p:Object = game.world.pointAt(game.player.x + dx, game.player.y + dy);
                MapInterface(page).move(p ? "[ Enter ]   " + p.label : "这里走不通。");
            }
        }

        private function interact(p:Object):void {
            path = null;
            if (!p) {
                MapInterface(page).move("走到标记旁，或点击地图上的角色。");
                return;
            }
            active = p.action;
            if (StoryData.rooms.indexOf(active) >= 0) {
                game.travel(active);
                explore();
            } else if (active == "echo") {
                encounter();
            } else if (active == "clue") {
                var clue:Array = game.investigate();
                book.save(game);
                note("info", clue[0], clue[1] + "\n\n收集星迹    " + game.player.clues.length + " / 3", "ok", "[ Enter ]  返回");
            } else if (active == "notice") {
                note("info", "最后的节目单",
                    "九月十九日，19:07。六声钟响以后，广播社最后一次亮起红灯。\n\n图书馆的艾米莉亚需要一位搭档读信。教室的林弦还在修复录音。你也可以去自习、录音，或调查三处星号，找出第七声钟的秘密。",
                    "ok", "[ Enter ]  返回");
            } else {
                show("choice", new DialogueBox(send, game, active));
            }
        }

        private function choose(index:int):void {
            if (screen == "map" && index < StoryData.rooms.length) {
                var room:String = StoryData.rooms[index];
                if (room != game.world.room) game.travel(room);
                explore();
            } else if (screen == "choice" && index < game.scene(active).choices.length) {
                var response:String = game.choose(active, index);
                book.save(game);
                show("reply", new DialogueBox(send, game, active, response));
            } else if (screen == "finale" && index < game.available().length) {
                var ending:String = game.available()[index];
                if (book.archive.indexOf(ending) < 0) book.archive.push(ending);
                book.save(game);
                show("ending", new Broadcast(send, game, ending));
            }
        }

        private function chat(message:String = ""):void {
            var view:DialogueBox = new DialogueBox(send, game, active, message, true, online, pending);
            show("chat", view);
            if (view.input) stage.focus = view.input;
        }

        private function submit():void {
            if (pending) return;
            var question:String = DialogueBox(page).input.text.replace(/^\s+|\s+$/g, "");
            if (!question) return;
            var friend:CharacterAI = game.friends[active];
            if (!online) {
                friend.logChat(question, friend.getDialogue(question));
                chat();
                return;
            }
            pending = true;
            chat("正在收听……按 Esc 取消。");
            bridge.ask(friend, game, question, function(result:String):void {
                pending = false;
                if (!result) {
                    online = false;
                    result = "（服务不可用，已切回离线）" + friend.getDialogue(question);
                }
                friend.logChat(question, result, online);
                chat();
            });
        }

        private function back():void {
            switch (screen) {
                case "title": return;
                case "chat":
                    bridge.cancel();
                    pending = false;
                    show("choice", new DialogueBox(send, game, active));
                    return;
                case "world": pause(); return;
                case "choice": case "info": case "reply": case "map": case "journal": case "pause": case "tuner":
                    explore(); return;
                case "help":
                    if (origin == "pause") { pause(); return; }
                    break;
                case "review": show("album", new Notebook(send, "album", game, book.archive)); return;
            }
            title();
        }

        private function send(action:String):void {
            if (action == "ok" && page.finishTyping()) return;
            if (action == "back") { back(); return; }
            music.select();
            var parts:Array = action.split(":");
            switch (parts[0]) {
                case "echo": encounter(); break;
                case "view": MapInterface.overhead = !MapInterface.overhead; explore(); break;
                case "duel": battle(parts[1]); break;
                case "ok":
                    if (screen == "title") send(book.load() ? "continue" : "new");
                    else if (screen == "confirm") prologue();
                    else if (screen == "intro") {
                        game = new NarrativeEngine();
                        book.save(game);
                        explore();
                    } else if (screen == "world") interact(game.world.nearby());
                    else if (screen == "tuner") {
                        if (game.receive(RadioDial(page).frequency)) {
                            book.save(game);
                            explore("已收录「" + game.station.label + "」");
                        } else RadioDial(page).hint();
                    }
                    else if (screen == "chat") submit();
                    else if (screen != "choice" && screen != "finale" && screen != "map") back();
                    break;
                case "new":
                    if (book.load()) note("confirm", "重新开始？", "新故事会覆盖当前进度。已收听的结局会保留在结局册里。", "ok", "[ Enter ]  确认重新开始");
                    else prologue();
                    break;
                case "continue":
                    game = book.load();
                    if (game) explore();
                    break;
                case "pause": pause(); break;
                case "tuner": show("tuner", new RadioDial(send, game, music)); break;
                case "dial": RadioDial(page).adjust(int(parts[1])); break;
                case "title": book.save(game); title(); break;
                case "save": explore(book.save(game) ? "已保存到本机。" : "本机存储不可用，本次运行内已保存。"); break;
                case "map": case "help": case "journal": case "album":
                    origin = screen;
                    show(action, new Notebook(send, action, game, book.archive));
                    break;
                case "pick": choose(int(parts[1])); break;
                case "chat": chat(); break;
                case "ai":
                    var draft:String = DialogueBox(page).input.text;
                    online = !online;
                    chat(online ? "已开启。只在你发送消息时请求模型，请勿输入个人信息。" : "已切换到离线对话。");
                    DialogueBox(page).input.text = draft;
                    DialogueBox(page).input.setSelection(draft.length, draft.length);
                    break;
                case "read": show("review", new Broadcast(send, game, parts[1], true)); break;
                case "again": explore(); break;
                case "tile":
                    var x:int = int(parts[1]);
                    var y:int = int(parts[2]);
                    path = game.world.pathTo(x, y);
                    target = game.world.pointAt(x, y);
                    if (!path) MapInterface(page).move("这里走不通。");
                    break;
                case "music":
                    book.music = !book.music;
                    book.save();
                    music.play(book.music);
                    if (screen == "title") title();
                    else explore();
                    break;
            }
        }

        private function keyDown(e:KeyboardEvent):void {
            var key:uint = e.keyCode;
            if (screen == "chat" && key == 113 && !pending) { send("ai"); return; }
            if (screen == "chat" && key != 13 && key != 27) return;
            var repeat:Boolean = held[key] === true;
            held[key] = true;
            if (screen == "duel") {
                if (repeat) return;
                if (key == 27 || key == 88) send("duel:back");
                else if (key == 90 || key == 13 || key == 32) send("duel:ok");
                else if (key >= 49 && key <= 52 && duel.options.length) send("duel:" + (key - 49));
                else if (duel.options.length) {
                    if (key == 37 || key == 38 || key == 65 || key == 87) send("duel:left");
                    if (key == 39 || key == 40 || key == 68 || key == 83) send("duel:right");
                }
                return;
            }
            if (key == 71 && !repeat) { GlyphScreen.mode = (GlyphScreen.mode + 1) % 3; return; }
            if (key == 73 && !repeat) { page.inspect(!page.inspecting); return; }
            if (page.inspecting) { if (key == 27 || key == 88) page.inspect(false); return; }
            if (repeat) return;
            if (screen == "world" && ((key >= 37 && key <= 40) || key == 65 || key == 68 || key == 87 || key == 83)) {
                if (horizontal() || vertical()) move(horizontal(), horizontal() ? 0 : vertical());
                walkDelay = 8;
                return;
            }
            if (key == 27 || key == 88) send("back");
            else if (screen == "world" && key == 74) send("echo");
            else if (screen == "world" && key == 81) send("view");
            else if (screen == "tuner" && (key == 37 || key == 65)) send("dial:-1");
            else if (screen == "tuner" && (key == 39 || key == 68)) send("dial:1");
            else if (screen != "world" && (key == 37 || key == 38 || key == 65 || key == 87)) page.selectNext(-1);
            else if (screen != "world" && (key == 39 || key == 40 || key == 68 || key == 83)) page.selectNext(1);
            else if (key == 82 && screen == "world") send("tuner");
            else if (key == 90 || key == 13 || key == 32) {
                if (key != 32 && page.selection && !page.finishTyping()) send(page.selection);
                else if (!page.selection || key == 32) send("ok");
            }
            else if (key >= 49 && key <= 54 && (screen == "choice" || screen == "map" || screen == "finale")) send("pick:" + (key - 49));
            else if (key == 86 && (screen == "world" || screen == "title")) send("music");
            else if (key == 72 && (screen == "pause" || screen == "title")) send("help");
            else if (key == 82 && screen == "title") send("album");
            else if (key == 82 && screen == "ending") send("again");
            else if (key == 78 && screen == "title") send("new");
            else if (key == 81 && screen == "pause") send("title");
            else if (key == 84 && screen == "choice" && game.friends[active]) send("chat");
            else if (key == 70 && (screen == "pause" || screen == "world")) send("save");
            else if (key == 77 && screen == "world") send("map");
            else if ((key == 69 || key == 67) && screen == "world") send("journal");
            else if ((key == 77 && screen == "map") || ((key == 69 || key == 67) && screen == "journal")) back();
        }
    }
}
