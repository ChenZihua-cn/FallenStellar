package {
    import core.*;
    import characters.CharacterAI;
    import flash.display.Sprite;
    import flash.text.TextField;
    import flash.text.TextFormat;

    /** Build with python scripts/build.py --test. Runs against the same AS3 classes as the game. */
    public class TestGame extends Sprite {
        private var checks:int = 0;
        private var report:TextField = new TextField();

        public function TestGame() {
            report.defaultTextFormat = new TextFormat("Consolas", 24, 0xE9E1C6);
            report.width = 1060;
            report.height = 670;
            addChild(report);
            try {
                grids();
                decisions();
                tuner();
                echoes();
                saves();
                say("PASS  " + checks + " checks");
            } catch (e:Error) {
                say("FAIL  " + e.toString());
                trace(e.getStackTrace());
            }
        }

        private function say(s:String):void {
            trace(s);
            report.appendText(s + "\n");
        }

        private function check(ok:Boolean, message:String):void {
            if (!ok) throw new Error(message);
            checks++;
        }

        private function grids():void {
            var game:NarrativeEngine = new NarrativeEngine();
            for each (var room:String in StoryData.rooms) {
                game.travel(room);
                var w:GridWorld = game.world;
                check(w.passable(game.player.x, game.player.y), "spawn " + room);
                check(!w.passable(-1, 2) && !w.passable(0, 0), "border");
                check(!w.step(1, 1), "diagonal");
                for each (var row:String in w.data.tiles) check(row.length == w.width, "row width");
                check(w.points.length == 5, "points");
                for each (var point:Object in w.points) {
                    var path:Array = w.pathTo(point.x, point.y);
                    check(path != null, "unreachable " + point.action);
                    for each (var step:Object in path)
                        check(w.step(step.x - game.player.x, step.y - game.player.y), "illegal path");
                    check(!w.step(point.x - game.player.x, point.y - game.player.y), "collision");
                    check(w.nearby() == point, "adjacency");
                }
                game.investigate();
                game.investigate();
            }
            check(game.player.clues.length == 3 && game.turn == 0, "clues");
            say("3 grids / 15 hotspots / collision / clues OK");
        }

        private function decisions():void {
            for each (var id:String in StoryData.cast) {
                for (var n:int = 0; n < 3; n++) {
                    var run:NarrativeEngine = new NarrativeEngine();
                    for (var i:int = 0; i < 6; ++i) {
                        check(run.scene(id).choices.length == 3, "branch missing");
                        check(run.choose(id, n).length > 0, "missing response");
                    }
                    check(run.finale && run.available().indexOf("solo") >= 0, "no final");
                    check((run.available().indexOf(id) >= 0) == (n < 2), "affection gate " + id);
                    var actor:CharacterAI = run.friends[id];
                    check(actor.memories.length == 6 && actor.getDialogue("记得").indexOf(actor.memories[5]) >= 0, "memory");
                    for (i = 0; i < 8; ++i) actor.logChat("a" + i, "b");
                    check(actor.recent.length == 4 && actor.getDialogue("刚才").indexOf("a7") >= 0, "recent");
                    check(actor.modelHistory.length == 0, "offline privacy");
                    actor.logChat("online", "reply", true);
                    check(actor.modelHistory.length == 1 && actor.modelHistory[0].ask == "online", "online context");
                    var blocked:Boolean = false;
                    try { run.choose(id, 0); } catch (error:Error) { blocked = true; }
                    check(blocked && run.turn == 6, "extra action");
                }
            }
            var team:NarrativeEngine = new NarrativeEngine();
            for each (var room:String in StoryData.rooms) {
                team.travel(room);
                team.investigate();
                team.choose("emilia", 0);
                team.choose("lin", 0);
            }
            check(team.available().join() == "emilia,lin,signal,solo", "group route");
            var solo:NarrativeEngine = new NarrativeEngine();
            for (i = 0; i < 6; ++i) solo.choose(i % 2 ? "studio" : "study", 0);
            check(solo.available().join() == "study,solo", "study gate");
            say("36 choices / memory / time / original routes OK");
        }

        private function tuner():void {
            var game:NarrativeEngine = new NarrativeEngine();
            var legacy:Object = JSON.parse(game.save());
            delete legacy.tapes;
            check(NarrativeEngine.restore(JSON.stringify(legacy)).tapes.length == 0, "legacy save");
            for each (var room:String in StoryData.rooms) {
                game.travel(room);
                var freq:int = game.station.frequency;
                var before:int = game.tapes.length;
                check(freq >= 960 && freq <= 980, "dial range");
                check(!game.receive(freq - 1) && !game.receive(freq + 1), "off station");
                check(game.receive(freq) && game.receive(freq), "lock and replay");
                check(game.tapes.length == before + 1 && !game.turn, "unique recording");
                game = NarrativeEngine.restore(game.save());
                check(game.tapes.length == before + 1, "recording persisted");
            }
            var invalid:Object = JSON.parse(game.save());
            invalid.tapes = ["campus", "campus", "campus"];
            check(!NarrativeEngine.restore(JSON.stringify(invalid)), "duplicated tapes");
            for (var i:int = 0; i < 6; ++i) game.choose("study", 0);
            check(game.available().join() == "study,time,solo", "radio ending");
            check(!game.receive(game.station.frequency), "finale is immutable");
            for each (var ending:String in StoryData.endings)
                check(StoryData.events.endings[ending].length == 2, "ending text " + ending);
            say("3 stations / old saves / ending texts OK");
        }

        private function echoes():void {
            var good:NarrativeEngine = new NarrativeEngine();
            var silent:NarrativeEngine = new NarrativeEngine();
            var legacy:Object = JSON.parse(good.save());
            delete legacy.echoes;
            legacy.x = 8;
            check(NarrativeEngine.restore(JSON.stringify(legacy)).player.x == 9, "old spawn correction");
            for each (var room:String in StoryData.rooms) {
                good.travel(room);
                silent.travel(room);
                var m:EchoDuel = new EchoDuel(room);
                m.select(1);
                check(m.phase == "turn" && !m.listened, "cannot skip listening");
                m.select(0);
                m.tick(1, 0, true);
                check(m.x == EchoDuel.W / 2 + 2.5 && m.notes.length > 0, "slow walk + spawn");
                m.back();
                m.tick(1, 0);
                check(m.frame == 1 && m.phase == "pause", "pause stops clock");
                m.select(0);
                check(m.phase == "wave", "resume");
                for (var j:int = 1; j < EchoDuel.DURATION; ++j) {
                    var dx:int = m.fragments < m.required && Math.abs(m.pickupX - m.x) > 4 ? (m.pickupX > m.x ? 1 : -1) : 0;
                    var dy:int = m.fragments < m.required && Math.abs(m.pickupY - m.y) > 4 ? (m.pickupY > m.y ? 1 : -1) : 0;
                    m.tick(dx,dy);
                }
                check(m.fragments == m.required, "collect notes " + room);
                check(m.listened && m.phase == "turn" && m.notes.length == 0, "finish wave " + room);
                m.select(1);
                check(m.phase == "reply" && m.foe.answers.length == 3, "response menu");
                m.select(m.foe.right);
                check(m.phase == "done" && good.resolveEcho(m.result), "resolve " + room);
                check(!good.resolveEcho("mute") && !good.turn, "one outcome only");
                m = new EchoDuel(room);
                m.select(3);
                m.select(0);
                check(m.phase == "wave", "missed meter");
                m.back();
                m.select(1);
                check(m.phase == "exit" && !m.result, "exit without progress");
                m = new EchoDuel(room);
                m.select(3);
                for (j = 0; j < 30; ++j) m.tick(0,0);
                m.select(0);
                check(m.result == "mute" && silent.resolveEcho(m.result), "mute");
                good = NarrativeEngine.restore(good.save());
                silent = NarrativeEngine.restore(silent.save());
                check(good.echoes[room] == "kind" && silent.echoes[room] == "mute", "memory");
            }
            var bad:Object = JSON.parse(good.save());
            m = new EchoDuel("campus");
            m.select(0);
            for (j = 0; j < EchoDuel.DURATION; ++j) m.tick(0,0);
            check(!m.listened && !m.result, "standing still cannot finish");
            bad.echoes.campus = 1;
            check(!NarrativeEngine.restore(JSON.stringify(bad)), "bad outcome");
            m = new EchoDuel("library");
            m.select(0);
            m.notes = [{x:m.x, y:m.y, vx:0,vy:0},{x:m.x, y:m.y, vx:0,vy:0}];
            m.tick(0,0);
            m.tick(0,0);
            check(m.life == 4 && m.grace > 0, "invulnerability");
            for (j = 0; j < 65; ++j) m.tick(-1,-1);
            check(m.x == 8 && m.y == 8, "arena edges");
            m.life = 1;
            m.grace = 0;
            m.notes = [{x:m.x, y:m.y, vx:0,vy:0}];
            m.tick(0,0);
            check(m.phase == "lost", "game over");
            m.select(0);
            check(m.phase == "turn" && m.life == 5 && !m.listened, "retry");
            m.life = 1;
            m.select(2);
            m.select(2);
            check(m.life == 4 && !m.tea, "one drink");
            check(good.scene("lin").line != silent.scene("lin").line, "dialogue remembers");
            check(good.scene("emilia").line != silent.scene("emilia").line, "cat memory");
            for (j = 0; j < 6; ++j) {
                good.choose("study",0);
                silent.choose("studio",0);
            }
            check(good.available().join() == "study,chorus,solo", "reunion ending");
            check(silent.available().join() == "quiet,solo", "silent ending");
            say("3 echoes / dodge / retry / pause / 8 endings OK");
        }

        private function saves():void {
            var game:NarrativeEngine = new NarrativeEngine();
            game.travel("library");
            game.world.step(0, -1);
            game.investigate();
            game.choose("emilia", 1);
            game.choose("lin", 2);
            var copy:NarrativeEngine = NarrativeEngine.restore(game.save());
            check(copy != null && copy.turn == 2 && copy.player.y == 6 && copy.player.clues[0] == "library", "round trip");
            check(copy.friends.emilia.stats.affection == 3 && copy.friends.lin.mood == "迟疑", "replay");
            check(NarrativeEngine.restore("{") == null && NarrativeEngine.restore("null") == null, "parse");
            var damaged:Object = JSON.parse(game.save());
            damaged.x = 0;
            check(!NarrativeEngine.restore(JSON.stringify(damaged)), "wall in save");
            damaged.x = 9;
            damaged.actions.push(["lin", 9]);
            check(!NarrativeEngine.restore(JSON.stringify(damaged)), "bad choice");
            say("Save round trip / invalid data OK");
        }
    }
}
