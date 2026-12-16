package core {
    /** Deterministic 30 Hz encounter. All positions and hit tests are in arena pixels. */
    public final class EchoDuel {
        public static const W:int = 516;
        public static const H:int = 196;
        public static const DURATION:int = 165;
        public static const LIFE:int = 5;
        public var foe:Object;
        public var pattern:int;
        public var phase:String = "turn";
        public var lastPhase:String;
        public var result:String;
        public var line:String;
        public var cursor:int;
        public var life:int = LIFE;
        public var tea:Boolean = true;
        public var listened:Boolean;
        public var frame:int;
        public var grace:int;
        public var x:Number;
        public var y:Number;
        public var notes:Array = [];
        public var fragments:int;
        public var required:int;
        public var pickupX:int;
        public var pickupY:int;
        private var rounds:int;

        public function EchoDuel(room:String) {
            foe = StoryData.events.echoes[room];
            pattern = StoryData.rooms.indexOf(room);
            if (!foe || pattern < 0) throw new ArgumentError("Unknown echo");
            line = foe.intro;
        }

        public function get options():Array {
            switch (phase) {
                case "turn": return ["倾听", "回应", tea ? "热茶 +3" : "空茶杯", "静音"];
                case "reply": return foe.answers;
                case "pause": return ["继续", "离开"];
                case "lost": return ["再试一次", "先离开"];
                case "done": return ["回到校园"];
            }
            return [];
        }

        public function get marker():int {
            return 12 + Math.abs(((frame * 8) % 984) - 492);
        }

        private function wave(msg:String):void {
            phase = "wave";
            line = msg;
            frame = grace = 0;
            x = W / 2;
            y = H * .65;
            fragments = 0;
            required = pattern == 2 ? 2 : 1;
            pickupX = pattern == 1 ? 258 : 138;
            pickupY = pattern == 1 ? 50 : 127;
            notes = [];
            ++rounds;
        }

        private function finish(outcome:String):void {
            result = outcome;
            phase = "done";
            cursor = 0;
            line = foe[outcome];
            notes = [];
        }

        public function back():void {
            if (phase == "reply" || phase == "meter") {
                phase = "turn";
                cursor = listened ? 1 : 0;
                line = listened ? foe.clue : foe.intro;
            } else if (phase == "pause") {
                phase = lastPhase;
                cursor = 0;
            } else if (phase == "lost" || phase == "done") phase = "exit";
            else {
                lastPhase = phase;
                phase = "pause";
                cursor = 0;
            }
        }

        public function select(i:int):void {
            if (phase == "meter") {
                if (Math.abs(marker - W / 2) <= 40) finish("mute");
                else wave("没能对准消音带。杂音反而越来越响了。");
                return;
            }
            if (i < 0 || i >= options.length) return;
            cursor = 0;
            switch (phase) {
                case "pause":
                    if (i) phase = "exit";
                    else back();
                    return;
                case "lost":
                    if (i) { phase = "exit"; return; }
                    life = LIFE;
                    listened = false;
                    tea = true;
                    rounds = 0;
                    line = foe.intro;
                    phase = "turn";
                    return;
                case "done": phase = "exit"; return;
                case "turn":
                    if (i == 0) wave(foe.pattern + "。碰到绿色音符，收回旋律。");
                    if (i == 1) {
                        if (listened) { phase = "reply"; line = foe.clue; }
                        else line = "它听不见你。先「倾听」，穿过这阵杂音。";
                    }
                    if (i == 2) {
                        cursor = 2;
                        if (!tea) line = "杯底只剩一片茶叶。";
                        else if (life == LIFE) line = "还很精神。把茶留到受伤的时候吧。";
                        else {
                            life = Math.min(LIFE, life + 3);
                            tea = false;
                            line = "你捧着杯子暖了暖手。信号恢复了。";
                        }
                    }
                    if (i == 3) {
                        frame = 0;
                        phase = "meter";
                        line = "在游标到达中央时按 Z。静音后，这段回声将从本轮故事里消失。";
                    }
                    return;
                case "reply":
                    if (i == foe.right) finish("kind");
                    else wave(foe.miss);
            }
        }

        private function note(px:Number, py:Number, vx:Number, vy:Number):void {
            notes.push({x:px, y:py, vx:vx, vy:vy});
        }

        private function spawn():void {
            var t:int = frame - 1;
            if (pattern == 0 && t % 26 == 0) {
                // The gap alternates sides of the centre line.
                var gap:int = [6, 3, 5, 8, 6, 4][int(t / 26) % 6];
                for (var col:int = 0; col < 13; ++col)
                    if (Math.abs(col - gap) > 1) note(18 + col * 40, -6, 0, 4.4);
            } else if (pattern == 1 && t % 22 == 0) {
                var side:Boolean = t % 44 == 0;
                var lane:int = (int(t / 22) + rounds) % 4;
                for (var row:int = 0; row < 7; ++row)
                    if (row < lane || row > lane + 2) note(side ? 0 : W, 14 + 28 * row, side ? 6 : -6, 0);
            } else if (pattern == 2 && t % 7 == 0) {
                for (var n:int = 0; n < 4; ++n) {
                    var angle:Number = (.1 + n + (t / 7 % 6) / 6) * Math.PI / 4;
                    note(W / 2, 0, Math.cos(angle) * 4.2, Math.sin(angle) * 4.2);
                }
            }
        }

        public function tick(dx:Number, dy:Number, slow:Boolean = false):void {
            if (phase == "meter") { ++frame; return; }
            if (phase != "wave") return;
            ++frame;
            var speed:Number = (slow ? 2.5 : 5.8) / Math.max(1, Math.sqrt(dx * dx + dy * dy));
            x = Math.max(8, Math.min(W - 8, x + dx * speed));
            y = Math.max(8, Math.min(H - 8, y + dy * speed));
            if (grace) --grace;
            if (fragments < required && (x - pickupX) * (x - pickupX) + (y - pickupY) * (y - pickupY) <= 400) {
                ++fragments;
                life = Math.min(LIFE, life + 1);
                pickupX = 378;
            }
            if (frame < DURATION - 22) spawn();
            for (var i:int = notes.length - 1; i >= 0; --i) {
                var p:Object = notes[i];
                p.x += p.vx;
                p.y += p.vy;
                if (p.x < -8 || p.x > W + 8 || p.y < -8 || p.y > H + 8) {
                    notes.splice(i, 1);
                    continue;
                }
                var a:Number = p.x - x, b:Number = p.y - y;
                if (!grace && a * a + b * b < 121) {
                    --life;
                    grace = 24;
                    notes.splice(i, 1);
                    if (life == 0) {
                        phase = "lost";
                        line = "你暂时听不清了。深呼吸，慢一点也没关系。";
                        notes = [];
                        return;
                    }
                }
            }
            if (frame >= DURATION) {
                notes = [];
                if (fragments == required) listened = true;
                cursor = listened ? 1 : 0;
                line = listened ? foe.clue : "还缺一段旋律。再试一次，用金星碰到绿色音符。";
                phase = "turn";
            }
        }
    }
}
