package ui {
    import core.GridWorld;
    import core.NarrativeEngine;
    import core.StoryData;
    import flash.display.Sprite;
    import flash.events.MouseEvent;
    import flash.text.TextField;

    public final class MapInterface extends Page {
        public static var overhead:Boolean = true;
        private var walk:WalkStage;
        private static const LEFT:int = 44;
        private static const TOP:int = 125;
        private static const CELL:int = 21;
        private var world:GridWorld;
        private var mark:TextField;
        private var prompt:TextField;
        private var count:int;
        private var columns:Array = [];

        public function MapInterface(callback:Function, game:NarrativeEngine, message:String, music:Boolean) {
            super(callback);
            world = game.world;
            if (overhead) {
                backdrop(world.room, "bottom", game.turn % 2 == 1);
                walk = new WalkStage(this,game,message,music);
                return;
            }
            var day:Array = StoryData.events.days[game.day];
            backdrop(world.room, "map", game.turn % 2 == 1);
            label("DAY  0" + (game.day + 1) + "    +    " + day[0] + "    /    " + world.data.en, 46, 27, 15, SUN, 452, MONO);
            label(world.data.name, 43, 60, 34, INK, 245, BOOK, 58);
            label(game.phase, 240, 68, 18, INK, 196, null, 41, "right");
            grid();
            for (var i:int = 0; i < world.points.length; i++) {
                var p:Object = world.points[i];
                var visited:Boolean = p.icon == "*" && game.player.clues.indexOf(world.room) >= 0;
                button("tile:" + p.x + ":" + p.y, "[ " + p.icon + " ]    " + p.label + (visited ? "  √" : ""),
                    50 + i % 2 * 201, 339 + int(i / 2) * 35, 201, visited ? DIM : color(p.icon), 17);
            }
            button("ok", "", 46, 434, 397, SUN, 18, 47);
            prompt = label("", 46, 442, 17, SUN, 416);
            mark = label("@", 0, 0, 20, INK, CELL, MONO, 35, "center");
            move(message);
            line(493, 50, 378);
            label(day[1] + "     /     剩余 " + (2 - game.turn % 2) + " 次行动      星迹 " + game.player.clues.length + " / 3",
                46, 507, 16, SUN, 422);
            paragraph(day[2], 46, 542, 396, 70, 16, 0xC3C6D3);
            button("map", "M   地图", 47, 621, 117);
            button("journal", "E   手记", 177, 621, 116);
            button("save", "F   存档", 309, 621, 123);
            button("tuner", "R   调频  " + game.tapes.length + " / 3", 483, 621, 176, SUN, 18);
            button("music", "V   音乐 " + (music ? "开" : "关"), 746, 622, 127, INK, 16);
            button("pause", "Esc   暂停", 891, 622, 143, INK, 16, 40, "right");
            paragraph(world.data.text[game.turn % 2], 578, 532, 451, 80, 17, INK);
            button("view", "Q   像素地图", 874, 27, 157, INK, 16, 42, "right");
        }

        private function color(ch:String):uint {
            if (ch == "*" || ch == "!") return SUN;
            if (ch == "A" || ch == "B") return ROSE;
            return SEA;
        }

        private function grid():void {
            for (var y:int = 0; y < world.height; y++) {
                var fields:Array = [];
                columns.push(fields);
                for (var x:int = 0; x < world.width; x++) {
                    var icon:String = world.tile(x, y);
                    var glyph:String = icon;
                    var tint:uint = color(icon);
                    var size:int = 17;
                    if (icon == "." || icon == "@") { glyph = "·"; tint = 0x556078; }
                    if (icon == "^") { glyph = "▲"; tint = 0x55897F; size = 14; }
                    if (icon == "=") { glyph = "[]"; tint = 0x9C91AC; size = 15; }
                    if (icon == "~") { glyph = "≈"; tint = 0x639DC4; }
                    if (icon == "*" && world.player.clues.indexOf(world.room) >= 0) tint = DIM;
                    if (icon == "#") {
                        tint = 0x566778;
                        glyph = x == 0 || x == world.width - 1 ? "│" : y == 0 || y == world.height - 1 ? "─" : "#";
                        if (y == 0 && x == 0) glyph = "┌";
                        if (y == 0 && x == world.width - 1) glyph = "┐";
                        if (y == world.height - 1 && x == 0) glyph = "└";
                        if (y == world.height - 1 && x == world.width - 1) glyph = "┘";
                    }
                    fields.push(label(glyph, LEFT + x * CELL, TOP + y * CELL, size, tint, CELL, null, 32, "center"));
                }
            }
            var hit:Sprite = new Sprite();
            hit.graphics.beginFill(0, 0);
            hit.graphics.drawRect(0, 0, CELL * world.width, CELL * world.height);
            hit.graphics.endFill();
            hit.x = LEFT;
            hit.y = TOP + 3;
            hit.buttonMode = true;
            hit.tabEnabled = false;
            hit.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void {
                send("tile:" + int(e.localX / CELL) + ":" + int(e.localY / CELL));
            });
            addChild(hit);
        }

        public function move(note:String = ""):void {
            if (walk) { walk.move(note); return; }
            if (mark.x >= LEFT) columns[int((mark.y - TOP) / CELL)][int((mark.x - LEFT) / CELL)].visible = true;
            mark.x = LEFT + world.player.x * CELL;
            mark.y = TOP + world.player.y * CELL;
            columns[world.player.y][world.player.x].visible = false;
            var p:Object = world.nearby();
            prompt.text = note || (p ? "Enter    " + p.label + "    →" : "WASD 移动，或点击地图走近目标");
        }

        override public function tick():void {
            super.tick();
            if (walk) { walk.tick(); return; }
            mark.alpha = .82 + .18 * Math.sin(++count * .13);
        }
    }
}
