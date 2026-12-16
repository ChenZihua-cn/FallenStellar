package ui {
    import core.NarrativeEngine;
    import core.StoryData;
    import characters.CharacterAI;
    import flash.display.Sprite;

    public final class Notebook extends Page {
        private var previews:Array = [];

        override public function tick():void {
            super.tick();
            for each (var image:GlyphScreen in previews) image.tick();
        }

        public function Notebook(send:Function, mode:String, game:NarrativeEngine, archive:Array) {
            super(send);
            backdrop("studio", "flat");
            var i:int;
            var item:String;
            switch (mode) {
                case "help":
                    header("收听指南", "ON AIR    /    CONTROLS");
                    var rows:Array = [
                        ["移动", "方向键或 WASD 走路，Shift 快走。Z 或回车交谈，X 或 Esc 返回，也可以点击地图。"],
                        ["地点", "M 换地点，Q 切换字符地图。调查金星能找到线索，R 调频可以收录来信。"],
                        ["回声", "J 遇见回声。倾听时用金星收集绿色音符，躲开杂音，Shift 慢移。也可以静音。"],
                        ["行动", "每天两个时段。剧情选择、自习、录音各消耗一次，其余免费。第三天晚上直播。"],
                        ["对话", "方向键选择，Z 确认，空格显示全文。T 写悄悄话。默认离线，AI 需本机服务。"],
                        ["记录", "C 或 E 手记，F 存档，X 暂停，V 音乐。行动后自动存档。G 切换显像，I 鉴赏。"]
                    ];
                    for (i = 0; i < rows.length; ++i) {
                        label(rows[i][0], 55, 170 + i * 68, 20, SUN, 156);
                        paragraph(rows[i][1], 184, 172 + i * 68, 846, 62, 18);
                    }
                    button("back", "[ Enter ]  返回", 52, 608, 300);
                    break;
                case "map":
                    header("校园导览", "CAMPUS    /    FAST TRAVEL");
                    for (i = 0; i < StoryData.rooms.length; ++i) {
                        var room:String = StoryData.rooms[i];
                        var place:Object = StoryData.events.places[room];
                        var x:int = 52 + 333 * i;
                        var view:GlyphScreen = new GlyphScreen(room, "", game.turn % 2 == 1);
                        view.clean = true;
                        view.scaleX = view.scaleY = .28;
                        view.x = x;
                        view.y = 181;
                        addChild(view);
                        previews.push(view);
                        var opt:Sprite = button("pick:" + i, "[ " + (i + 1) + " ]   " + place.name, x, 398, 310, SUN, 22, 50);
                        opt.graphics.beginFill(0,0);
                        opt.graphics.drawRect(0,-217,304,390);
                        opt.graphics.endFill();
                        label(["钟楼   /   节目单", "艾米莉亚   /   自习", "林弦   /   录音"][i], x, 463, 17, INK, 310);
                        label((game.world.room == room ? "你在这里    " : "") +
                              (game.player.clues.indexOf(room) >= 0 ? "★ 已调查" : "☆ 待探索"), x, 509, 16, DIM, 310);
                        var state:String = game.echoes[room];
                        label(StoryData.events.echoes[room].name + "    /    " +
                            (state == "kind" ? "和解" : state ? "静音" : "等你倾听"), x, 550, 16, state == "mute" ? ROSE : SEA, 310);
                    }
                    label("← → 选择    Z 出发    也可以按数字键或点击地点。路上不消耗行动。", 52, 611, 17, DIM);
                    break;
                case "journal":
                    header("节目手记", "DIARY    /    DAY 0" + (game.day + 1) + "    /    " + game.turn + " OF 6");
                    label(game.player.style + "    /    自习 " + game.player.study + "    录音 " + game.player.studio, 52, 166, 18, SUN, 360);
                    for (i = 0; i < StoryData.cast.length; ++i) {
                        var friend:CharacterAI = game.friends[StoryData.cast[i]];
                        label(friend.name + "    /    " + friend.impression, 52, 231 + 102 * i, 21, i ? ROSE : SEA, 356);
                        label("见面 " + friend.stats.familiarity + "    好感 " + friend.stats.affection + "    信赖 " + friend.stats.trust,
                            52, 271 + 102 * i, 16, DIM, 359);
                    }
                    label("第七声钟   " + game.player.clues.length + " / 3", 52, 441, 20, SUN, 340);
                    for (i = 0; i < 3; ++i) {
                        item = StoryData.rooms[i];
                        var found:Boolean = game.player.clues.indexOf(item) >= 0;
                        var data:Object = StoryData.events.places[item];
                        label(found ? "★  " + data.clue[0] : "☆  " + data.name, 52, 488 + 34 * i, 16, found ? SEA : DIM, 340);
                    }
                    label("那天说过的话", 430, 166, 19, SUN, 580);
                    for (i = 0; i < 6; ++i) {
                        var record:Object = game.history[i];
                        label("0" + (i + 1) + "    " + (record ? record.title : "……"), 430, 219 + i * 65, 16, DIM, 584);
                        if (record) label(record.choice, 475, 246 + i * 65, 16, INK, 554);
                    }
                    label("一起直播需要见面 3 次、好感 6、信赖 4。", 53, 619, 16, DIM, 395);
                    label("回声    和解 " + game.countEcho("kind") + "    静音 " + game.countEcho("mute"), 450, 619, 16, SEA, 333);
                    label("声音来信   " + game.tapes.length + " / 3", 802, 618, 16, SUN, 220, null, 40, "right");
                    break;
                case "album":
                    header("结局册    " + archive.length + " / " + StoryData.endings.length, "REWIND    /    ARCHIVE");
                    var hints:Array = ["邀请图书馆的她。", "邀请录音台旁的她。", "集齐三条线索，再与两人都见面，或录两次音。", "在图书馆自习三次。", "独自说晚安。", "在三个地点分别调频，收齐三封声音来信。", "听完三只回声的请求，和它们成为朋友。", "把三个地点的回声都调到静音。"];
                    for (i = 0; i < StoryData.endings.length; ++i) {
                        item = StoryData.endings[i];
                        if (archive.indexOf(item) >= 0)
                            button("read:" + item, "★   " + StoryData.events.endings[item][0], 54, 164 + i * 54, 360, SUN, 20);
                        else label("☆   未收听", 54, 164 + i * 54, 19, DIM, 350);
                        label(hints[i], 426, 166 + i * 54, 17, INK, 600);
                    }
                    label("↑ ↓ 选择已点亮的结局    Z 重读    X 返回", 54, 611, 17, DIM);
                    break;
            }
        }
    }
}
