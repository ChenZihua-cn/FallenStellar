package ui {
    import core.Chiptune;
    import core.NarrativeEngine;
    import flash.display.Sprite;
    import flash.events.MouseEvent;
    import flash.text.TextField;

    /** All frequencies use integer tenths of MHz, including save and match tests. */
    public final class RadioDial extends Page {
        public var frequency:int = 970;
        private var station:Object;
        private var music:Chiptune;
        private var numeric:TextField;
        private var cursor:TextField;
        private var reception:TextField;
        private var voice:TextField;
        private var wave:TextField;
        private var hintText:TextField;
        private var phase:int;
        private var noise:Number;
        private var dust:Array = [];

        public function RadioDial(callback:Function, game:NarrativeEngine, sound:Chiptune) {
            super(callback);
            station = game.station;
            music = sound;
            backdrop("studio", "right");
            for (var i:int = 0; i < 16; ++i)
                dust.push(label("", 0, 13 + i * 39, 11, 0xCCDAEE, 540, MONO, 24));
            label("AIR MAIL   /   " + game.world.data.en, 608, 44, 16, SEA, 301, MONO);
            button("back", "Esc  返回", 916, 40, 115, DIM, 16, 38, "right");
            label("声音来信", 605, 93, 34, INK, 435, BOOK, 64);
            numeric = label("", 608, 155, 32, SUN, 426, MONO, 53);
            for (i = 0; i <= 20; ++i) label(i % 5 ? "·" : "|", 610 + i * 20, 216, 16, DIM, 18, MONO);
            label("96.0", 606, 254, 15, DIM, 99, MONO);
            label("97.0", 798, 254, 15, DIM, 115, MONO);
            label("98.0", 982, 254, 15, DIM, 77, MONO);
            cursor = label("▲", 0, 231, 14, SUN, 27);
            var bar:Sprite = new Sprite();
            bar.graphics.beginFill(0, 0);
            bar.graphics.drawRect(0,0,420,60);
            bar.graphics.endFill();
            bar.x = 606;
            bar.y = 215;
            bar.buttonMode = true;
            bar.tabEnabled = false;
            bar.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void {
                adjust(960 + Math.round((e.localX - 10) / 20) - frequency);
            });
            addChild(bar);
            wave = label("", 608, 297, 16, SEA, 445, MONO, 44);
            reception = label("", 608, 353, 18, SUN, 427);
            voice = paragraph("", 608, 396, 426, 149, 18, INK);
            button("dial:-1", "←   减 0.1", 608, 550, 197, INK, 17);
            button("dial:1", "加 0.1   →", 831, 550, 193, INK, 17, 38, "right");
            hintText = label("", 608, 614, 17, SUN, 431);
            button("ok", "", 608, 598, 423, SUN, 18, 63);
            label(game.world.data.name + "    /    已收录 " + game.tapes.length + " 封", 50, 595, 20, INK, 442);
            if (game.tapes.indexOf(game.world.room) >= 0) frequency = station.frequency;
            adjust(0);
        }

        public function adjust(step:int):void {
            frequency = Math.max(960, Math.min(980, frequency + step));
            numeric.text = "FM   " + (frequency / 10).toFixed(1) + "   MHz";
            cursor.x = 607 + (frequency - 960) * 20;
            noise = Math.min(1, Math.abs(frequency - station.frequency) / 11);
            music.interference = noise;
            reception.text = noise ? "信号强度    " + Math.round((1 - noise) * 100) + "%" : "◆   " + station.label;
            voice.text = noise ? "旧录音藏在沙沙声里。按左右键或点刻度调频，信号越强，来信就越清晰。" : station.story;
            hintText.text = noise ? "Enter    接收提示" : "Enter    收录这封来信    →";
        }

        public function hint():void {
            hintText.text = frequency < station.frequency ? "往右，试试更高的频率  →" : "←  往左，试试更低的频率";
        }

        override public function tick():void {
            super.tick();
            if (inspecting || ++phase % 3) return;
            var s:String = "";
            for (var i:int = 0; i < 46; ++i) {
                var magnitude:Number = Math.abs(Math.sin(.35 * i - .16 * phase)) * (1 - noise) + Math.random() * noise;
                s += ".:-+!*%#".charAt(int(7.99 * magnitude));
            }
            wave.text = s;
            for each (var stripe:TextField in dust) {
                stripe.alpha = noise * (.09 + Math.random() * .34);
                stripe.x = Math.random() * 95;
                stripe.text = s + "   " + s.substr(2,25);
            }
        }
    }
}
