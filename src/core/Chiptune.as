package core {
    import flash.media.Sound;
    import flash.media.SoundChannel;
    import flash.events.SampleDataEvent;

    /** Original eight-bar loop. Low-level triangle bass, pulse lead and a short key tone. */
    public final class Chiptune {
        private var sound:Sound = new Sound();
        private var channel:SoundChannel;
        private var melody:Array = [76,0,79,81,83,0,79,0, 74,0,78,79,81,0,78,0,
            72,0,76,79,83,81,79,0, 71,0,74,78,79,0,0,0,
            76,79,83,0,86,0,83,0, 81,0,79,76,74,0,0,0,
            72,0,76,79,78,0,74,0, 71,0,74,78,76,0,0,0];
        private var bass:Array = [48,50,45,43,48,47,50,52];
        private var solo:Array = [76,71,79,71,81,71,83,0, 78,74,81,74,83,74,86,83,
            79,76,84,76,83,76,81,79, 78,71,78,83,78,76,74,0];
        private var riff:Array = [40,38,36,35];
        private var duel:Boolean;
        private var crash:int;
        private var cursor:int;
        private var lead:Number;
        private var low:Number;
        private var key:int;
        private var pitch:Number;
        public var interference:Number = 0;

        public function Chiptune() {
            sound.addEventListener(SampleDataEvent.SAMPLE_DATA, fill);
        }

        public function play(enabled:Boolean):void {
            if (channel) channel.stop();
            channel = null;
            if (enabled) {
                try { channel = sound.play(); }
                catch (ignored:Error) { trace("[Music] Audio unavailable"); }
            }
        }

        public function select():void { key = 2100; }
        public function hit():void { crash = 3900; }

        public function set encounter(value:Boolean):void {
            if (duel == value) return;
            duel = value;
            cursor = 0;
        }

        private function rate(note:int):Number {
            return 440 * Math.pow(2, (note - 69) / 12) / 44100;
        }

        private function fill(e:SampleDataEvent):void {
            var beat:int = duel ? 6550 : 12500;
            var tune:Array = duel ? solo : melody;
            var root:Array = duel ? riff : bass;
            var step:int = int(cursor / beat) % tune.length;
            for (var i:int = 0; i < 4096; ++i) {
                var offset:int = cursor % beat;
                if (offset == 0) {
                    step = int(cursor / beat) % tune.length;
                    pitch = tune[step] ? rate(tune[step]) : 0;
                    low = rate(root[int(step / 8)]);
                }
                var fade:Number = 1 - offset / beat;
                lead = (lead + pitch) % 1;
                var v:Number = pitch ? (lead < .31 ? .043 : -.02) * fade * fade * Math.min(offset / 210, 1) : 0;
                v += .026 * (Math.abs((cursor * low % 1) - .5) * 4 - 1) * (1 - cursor % (beat * 8) / (beat * 8));
                if (key > 0) v += .035 * Math.sin(key-- * .12) * key / 2100;
                if (duel && !(step % 2) && offset < 3100) v += .045 * Math.sin(Math.sqrt(offset) * 1.7) * (1 - offset / 3100);
                if (crash > 0) v += (Math.random() - .5) * .16 * (crash--) / 3900;
                if (interference > 0) v = v * (1 - interference * .8) + .026 * interference * (Math.random() - .5);
                e.data.writeFloat(v);
                e.data.writeFloat(v);
                cursor = (cursor + 1) % (beat * tune.length);
            }
        }
    }
}
