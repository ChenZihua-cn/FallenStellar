package ui {
    import core.EchoDuel;
    import flash.display.Bitmap;
    import flash.display.Graphics;
    import flash.display.Sprite;
    import flash.geom.Rectangle;
    import flash.text.TextField;

    /** A single focus for the player, cursor and hazards. Reuse notes across frames. */
    public final class EchoScene extends Page {
        private static const L:int = 282;
        private static const T:int = 299;
        private var model:EchoDuel;
        private var tint:uint;
        private var mascot:Bitmap;
        private var body:TextField;
        private var signal:TextField;
        private var help:TextField;
        private var options:Page;
        private var track:Sprite = new Sprite();
        private var orchestra:Sprite = new Sprite();
        private var lights:Sprite = new Sprite();
        private var top:Sprite = new Sprite();
        private var pool:Array = [];
        private var star:Bitmap;
        private var pickup:Bitmap;
        private var count:TextField;
        private var time:int;
        private var last:String = "";
        private var script:String = "";
        private var revealed:int;

        public function EchoScene(callback:Function, duel:EchoDuel, room:String) {
            super(callback);
            model = duel;
            tint = uint("0x" + model.foe.color);
            graphics.beginFill(0x060611);
            graphics.drawRect(0,0,1080,680);
            graphics.endFill();
            for (var i:int = 0; i < 133; ++i) {
                graphics.beginFill(i % 4 ? 0x869bd6 : tint, .14 + (i % 6) * .07);
                graphics.drawRect(23 + i * 331 % 1035, 52 + i * 2017 % 458, 2, 2);
                graphics.endFill();
            }
            addChild(lights);
            addChild(top);
            label("FM 97.0    //    " + model.foe.mark, 50, 22, 16, tint, 356, MONO);
            button("duel:back", "X / Esc  退回", 847, 18, 185, DIM, 16, 36, "right");
            mascot = PixelType.glyph(PixelType.echo(room), 7, tint);
            mascot.x = int(302 - mascot.width / 2);
            top.addChild(mascot);
            box(top.graphics, 477, 75, 515, 159, INK);
            top.graphics.beginFill(INK);
            top.graphics.drawRect(465,147,14,6);
            top.graphics.drawRect(455,153,14,6);
            top.graphics.endFill();
            top.graphics.beginFill(0x060611);
            top.graphics.drawRect(471,153,14,6);
            top.graphics.endFill();
            label(model.foe.name, 504, 90, 25, tint, 412, BOOK);
            body = paragraph("", 505, 139, 460, 91, 19);
            addChild(track);
            orchestra.mouseEnabled = orchestra.mouseChildren = false;
            orchestra.x = L;
            orchestra.y = T;
            orchestra.scrollRect = new Rectangle(0, 0, EchoDuel.W, EchoDuel.H);
            addChild(orchestra);
            pickup = PixelType.glyph("note", 4, 0x5affc4);
            orchestra.addChild(pickup);
            star = PixelType.glyph("star", 2, 0xffaa21);
            orchestra.addChild(star);
            signal = label("", 49, 526, 17, SUN, 429);
            count = label("", 73, 373, 19, SEA, 190, null, 43, "center");
            help = label("", 357, 525, 17, INK, 673, null, 40, "right");
            refresh();
        }

        private function box(g:Graphics, x:int, y:int, w:int, h:int, color:uint):void {
            g.beginFill(color);
            g.drawRect(x + 6,y,w - 12,h);
            g.drawRect(x,y + 6,w,h - 12);
            g.endFill();
            g.beginFill(0x060611);
            g.drawRect(x + 5,y + 5,w - 10,h - 10);
            g.endFill();
        }

        public function refresh():void {
            var m:EchoDuel = model;
            var phase:String = m.phase;
            if (script != m.line) {
                script = m.line;
                revealed = 0;
                body.text = "";
            }
            signal.text = "信号   " + m.life + " / 5      " + new Array(m.life + 1).join("◆ ") +
                new Array(6 - m.life).join("◇ ");
            count.text = phase == "wave" ? "旋律    " + m.fragments + " / " + m.required : "";
            var signature:String = [phase, m.cursor, m.tea, m.result].join(":");
            if (signature == last) return;
            last = signature;
            if (options) removeChild(options);
            options = new Page(send);
            addChild(options);
            var list:Array = m.options;
            orchestra.visible = phase == "wave";
            track.visible = phase == "wave" || phase == "meter";
            if (track.visible) {
                help.text = phase == "wave" ? "方向键 / WASD  移动金星     Shift  慢移     Esc  暂停" : "Z / Enter  确认静音     X  取消";
                if (phase == "wave") options.label("躲开白色杂音，收集绿色音符", 280, 588, 21, SEA, 520, null, 55, "center");
                else options.button("duel:ok", "◆     按 下 静 音     ◆", 290, 588, 500, tint, 22, 62, "center");
                return;
            }
            var caption:String = {
                turn:m.listened ? "你听清了它的声音。试着回应它。" : "每段杂音里，都藏着一句没说完的话。",
                reply:"你想怎么回应？", lost:"信号中断", pause:"收听暂停",
                done:m.result == "kind" ? "它愿意留下来，陪你播完最后一期。" : "频道安静了。"
            }[phase];
            var panel:Graphics = options.graphics;
            box(panel, 95, 303, 890, 181, 0xc5d0e6);
            options.label("✦", 140, 355, 29, tint, 42);
            options.paragraph(caption, 194, 352, 745, 77, 24);
            options.label(phase == "turn" ? (m.listened ? "RECEIVED" : "LISTEN") : phase.toUpperCase(),
                746, 439, 15, DIM, 205, MONO, 27, "right");
            help.text = "方向键  选择      Z / Enter  确认      数字键  直选";
            var width:int = Math.min(482, int(1000 / list.length));
            for (var i:int = 0; i < list.length; ++i) {
                var chosen:Boolean = i == m.cursor;
                var left:int = 540 - list.length * width / 2 + i * width + 9;
                var ink:uint = chosen ? SUN : (phase == "turn" && i == 3 ? ROSE : tint);
                box(panel, left, 572, width - 18, 70, chosen ? SUN : 0x545871);
                options.button("duel:" + i, (chosen ? "◆ " : "") + (i + 1) + "   " + list[i],
                    left, 591, width - 18, ink, 20, 47, "center");
            }
        }

        private function arena():void {
            var m:EchoDuel = model;
            var g:Graphics = track.graphics;
            g.clear();
            box(g,L-5,T-5,EchoDuel.W+10,EchoDuel.H+10,m.grace > 19 ? ROSE : INK);
            if (m.phase == "meter") {
                for (var j:int = -11; j <= 11; ++j) {
                    var h:int = 70 - Math.abs(j) * 5;
                    g.beginFill(Math.abs(j) < 2 ? SUN : 0x414461);
                    g.drawRect(534 + j * 22,T + 98 - h,12,h * 2);
                    g.endFill();
                }
                g.beginFill(INK);
                g.drawRect(L + m.marker - 3,T + 6,6,EchoDuel.H - 12);
                g.endFill();
                return;
            }
            g.beginFill(tint);
            g.drawRect(L, T - 21, EchoDuel.W * (1 - m.frame / EchoDuel.DURATION), 5);
            g.endFill();
            star.x = int(m.x) - 9;
            star.y = int(m.y) - 9;
            pickup.visible = m.fragments < m.required;
            if (pickup.visible) {
                pickup.x = m.pickupX - 10;
                pickup.y = m.pickupY - 13;
                g.lineStyle(2,0x5affc4,.9);
                g.drawCircle(L + m.pickupX,T + m.pickupY,19 + 2 * Math.sin(time * .27));
                g.lineStyle();
            }
            star.alpha = m.grace && m.grace % 6 < 3 ? .62 : 1;
            var i:int;
            for (i = 0; i < m.notes.length; ++i) {
                if (pool.length <= i) {
                    var b:Bitmap = PixelType.glyph(["drop","page","note"][m.pattern], 2, m.pattern == 2 ? INK : tint);
                    pool.push(b);
                    orchestra.addChildAt(b, 0);
                }
                b = pool[i];
                b.visible = true;
                b.x = int(m.notes[i].x) - 5;
                b.y = int(m.notes[i].y) - 5;
            }
            for (; i < pool.length; ++i) pool[i].visible = false;
        }

        override public function tick():void {
            if (revealed < script.length) body.text = script.substr(0, revealed += 2);
            mascot.y = 64 + int(Math.sin(time * .085) * 6);
            if (track.visible) arena();
            if (++time % 2) return;
            var g:Graphics = lights.graphics;
            g.clear();
            for (var i:int = 0; i < 60; ++i) {
                var v:Number = Math.abs(Math.sin(time * .09 + i * .31) * Math.cos(i * .33 - time * .064));
                var height:int = 2 + int(17 * v);
                g.beginFill(tint, .28 + .37 * v);
                g.drawRect(123 + i * 6, 263 - height, 4, height);
                g.endFill();
            }
        }
    }
}
