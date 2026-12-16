package ui {
    import core.GridWorld;
    import core.NarrativeEngine;
    import core.TextRenderer;
    import flash.display.Bitmap;
    import flash.display.Sprite;
    import flash.events.MouseEvent;
    import flash.text.TextField;

    /** A full-size presentation of GridWorld. Both map views use the same paths and tiles. */
    public final class WalkStage extends Sprite {
        private static const LEFT:int = 27;
        private static const TOP:int = 51;
        private static const DX:int = 54;
        private static const DY:int = 48;
        private var game:NarrativeEngine;
        private var world:GridWorld;
        private var hero:Bitmap;
        private var shadow:Sprite = new Sprite();
        private var weather:Sprite = new Sprite();
        private var prompt:TextField;
        private var scenery:Array = [];
        private var clock:int;
        private var face:String = "pilot";
        private var fromX:Number = 0;
        private var fromY:Number = 0;
        private var destX:Number;
        private var destY:Number;
        private var step:int;
        private var foot:int;
        private var facing:int = 1;

        public function WalkStage(page:Page, run:NarrativeEngine, message:String, music:Boolean) {
            game = run;
            world = run.world;
            page.addChild(this);
            graphics.beginFill(0x040611,.92);
            graphics.drawRect(0,0,1080,48);
            graphics.drawRect(0,525,1080,155);
            graphics.endFill();
            var ground:Bitmap = TileArt.floor(world, run.turn % 2 == 1);
            ground.x = LEFT;
            ground.y = TOP;
            addChild(ground);
            for each (var pt:Object in world.points) {
                var id:String = pt.action;
                var color:uint = Page.SEA;
                var scale:Number = 3;
                if (id == "clue") {
                    id = "star";
                    color = game.player.clues.indexOf(world.room) >= 0 ? Page.DIM : 0xffbf24;
                    scale = 4;
                } else if (id == "echo") {
                    id = PixelType.echo(world.room);
                    scale = 1.5;
                    color = uint("0x" + game.echo.color);
                } else if (id == "notice") id = "board";
                else if (id == "study") id = "desk";
                else if (id == "studio") id = "mixer";
                else if (id == "classroom" || id == "library" || id == "campus") id = "door";
                var icon:Bitmap = PixelType.glyph(id,scale,color);
                icon.x = int(LEFT + (pt.x + .5) * DX - icon.width / 2);
                icon.y = TOP + (pt.y + 1) * DY - icon.height - 4;
                if (pt.action == "echo" && game.echoes[world.room] == "mute") icon.alpha = .23;
                addChild(icon);
                scenery.push({sprite:icon, y:icon.y, key:pt.icon});
                if (id == "door" || id == "desk" || id == "mixer" || id == "board") {
                    var caption:TextField = TextRenderer.put(this,pt.label,
                        LEFT + pt.x * DX - 12, icon.y - 26, 15, Page.INK, 78, 25, null, "center");
                    if (id == "board") { caption.x += 69; caption.y = icon.y + 3; }
                    caption.background = true;
                    caption.backgroundColor = 0x191829;
                    scenery[scenery.length - 1].caption = caption;
                }
            }
            shadow.graphics.beginFill(0x110f21,.58);
            shadow.graphics.drawRect(-18,-4,36,7);
            shadow.graphics.drawRect(-13,-6,26,11);
            shadow.graphics.endFill();
            addChild(shadow);
            hero = PixelType.glyph(face,3);
            addChild(hero);
            addChild(weather);
            var hit:Sprite = new Sprite();
            hit.graphics.beginFill(0,0);
            hit.graphics.drawRect(0,0,world.width * DX,world.height * DY);
            hit.graphics.endFill();
            hit.x = LEFT;
            hit.y = TOP;
            hit.buttonMode = true;
            hit.tabEnabled = false;
            hit.addEventListener(MouseEvent.CLICK,function(e:MouseEvent):void {
                page.send("tile:" + int(e.localX / DX) + ":" + int(e.localY / DY));
            });
            addChild(hit);
            page.label("DAY  0" + (game.day + 1), 46, 11, 18, Page.SUN, 118, Page.MONO, 32);
            page.label(world.data.name + "     /     " + game.phase, 161, 9, 17, Page.INK, 329, null, 33);
            page.label("行动   " + (2 - game.turn % 2) + " / 2", 523, 9, 17, Page.SUN, 153, null, 33);
            page.button("echo","J   回声   " + (game.countEcho("kind") + game.countEcho("mute")) + " / 3",
                702, 9, 169, Page.SEA, 17, 36);
            page.button("view", "Q   字符地图", 868, 9, 165, Page.DIM, 17, 36,"right");
            graphics.beginFill(0xb8b8d3);
            graphics.drawRect(46,536,988,3);
            graphics.drawRect(46,609,988,3);
            graphics.drawRect(46,539,3,70);
            graphics.drawRect(1031,539,3,70);
            graphics.endFill();
            prompt = page.label("", 70, 558, 20, Page.SUN, 433);
            page.button("ok","",50,542,452,Page.SUN,18,60);
            page.label(world.data.text[game.turn % 2], 487, 560, 16, Page.INK, 530, null, 43, "right");
            page.button("map","M   换地点", 48, 630, 137, Page.SEA,17);
            page.button("journal","C   手记", 207, 630, 112, Page.SEA,17);
            page.button("tuner","R   调频  " + game.tapes.length + " / 3", 355, 630, 160, Page.SUN,17);
            page.button("save","F   存档", 548, 630, 100, Page.SEA,17);
            page.button("music","V   音乐 " + (music ? "开" : "关"), 703, 630, 127, Page.INK,17);
            page.button("pause","X   暂停", 898, 630, 131, Page.INK,17,36,"right");
            destX = LEFT + (world.player.x + .5) * DX;
            destY = TOP + (world.player.y + 1) * DY - 6;
            place();
            move(message);
        }

        public function move(message:String = ""):void {
            var px:int = LEFT + (world.player.x + .5) * DX;
            var py:int = TOP + (world.player.y + 1) * DY - 6;
            if (px != destX || py != destY) {
                fromX = shadow.x;
                fromY = shadow.y;
                face = py < destY ? "back" : "pilot";
                if (px != destX) facing = px < destX ? -1 : 1;
                destX = px;
                destY = py;
                step = 4;
                foot = foot == 1 ? 2 : 1;
                hero.bitmapData = PixelType.glyph(face,3,0xffbc61,foot).bitmapData;
                hero.scaleX = facing * 3;
            }
            var adjacent:Object = world.nearby();
            for each (var obj:Object in scenery) {
                var label:TextField = obj.caption;
                if (label) label.visible = !(px + 21 >= label.x && px - 21 < label.x + label.width &&
                    py > label.y && py - 54 < label.y + label.height);
            }
            var name:String = adjacent ? adjacent.label : "";
            if (adjacent && adjacent.icon == "?") name = "听听「" + name + "」";
            prompt.text = message || (adjacent ? "◆  Z   " + name : "方向键移动    Z 交谈    Shift 快走");
        }

        private function place():void {
            shadow.x = Math.round(destX + (fromX - destX) * step / 4);
            shadow.y = Math.round(destY + (fromY - destY) * step / 4);
            hero.x = shadow.x - 22 * facing;
            hero.y = shadow.y - hero.height + (step ? -2 : 0);
        }

        public function tick():void {
            ++clock;
            if (step) {
                --step;
                if (!step) hero.bitmapData = PixelType.glyph(face,3).bitmapData;
                place();
            }
            for each (var o:Object in scenery) {
                if (o.key == "?" || o.key == "*") o.sprite.y = o.y + int(Math.sin(clock * .11 + o.y) * 3);
                if (o.key == "A" || o.key == "B") o.sprite.y = o.y + (clock % 48 < 22 ? 0 : 2);
            }
            if (clock % 2) return;
            weather.graphics.clear();
            var rain:Boolean = game.day == 1 && world.room == "campus";
            for (var i:int = 0; i < (rain ? 71 : 26); ++i) {
                var x:int = 89 + (i * 251 + int(clock * .55)) % 898;
                var y:int = 76 + (i * 137 + int(clock * (rain ? 7 : .5))) % 413;
                weather.graphics.beginFill(rain ? 0xb2d9ff : 0xffd885,.4 + Math.sin(i + clock * .08) * .25);
                weather.graphics.drawRect(x,y,2,rain ? 11 : 2);
                weather.graphics.endFill();
            }
        }
    }
}
