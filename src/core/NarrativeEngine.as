package core {
    import characters.CharacterAI;
    import characters.PlayerCharacter;

    /** The six decisions are the source of truth, including when restoring a save. */
    public final class NarrativeEngine {
        public var player:PlayerCharacter = new PlayerCharacter();
        public var friends:Object = {emilia:new CharacterAI("emilia"), lin:new CharacterAI("lin")};
        public var history:Array = [];
        public var tapes:Array = [];
        public var echoes:Object = {};
        public var world:GridWorld = new GridWorld("campus", player);

        public function NarrativeEngine() {}

        public function get turn():int { return history.length; }
        public function get day():int { return Math.min(2, int(turn / 2)); }
        public function get finale():Boolean { return turn == 6; }
        public function get phase():String {
            return finale ? "直播  19:07" : (turn % 2 ? "放学  17:40" : "午休  12:20");
        }

        public function travel(room:String):void {
            if (StoryData.rooms.indexOf(room) < 0) throw new ArgumentError("Unknown room");
            world = new GridWorld(room, player);
        }

        public function investigate():Array {
            if (player.clues.indexOf(world.room) == -1) player.clues.push(world.room);
            return world.data.clue;
        }

        public function get station():Object { return StoryData.events.stations[world.room]; }

        public function get echo():Object { return StoryData.events.echoes[world.room]; }

        public function resolveEcho(outcome:String):Boolean {
            if (finale || echoes[world.room] || (outcome != "kind" && outcome != "mute")) return false;
            echoes[world.room] = outcome;
            return true;
        }

        public function countEcho(outcome:String):int {
            var n:int = 0;
            for each (var id:String in StoryData.rooms)
                if (echoes[id] == outcome) ++n;
            return n;
        }

        public function receive(frequency:int):Boolean {
            if (frequency != station.frequency || finale) return false;
            if (tapes.indexOf(world.room) < 0) tapes.push(world.room);
            return true;
        }

        public function scene(id:String):Object {
            if (finale) throw new ArgumentError("Already on air");
            if (StoryData.cast.indexOf(id) >= 0) {
                var n:int = friends[id].stats.familiarity;
                var original:Object = StoryData.lines[id][n];
                var room:String = id == "emilia" ? "library" : "classroom";
                if (!n && echoes[room]) {
                    var extra:String = StoryData.events.echoes[room].greeting[echoes[room]];
                    return {title:original.title, line:extra + "\n" + original.line, choices:original.choices};
                }
                return original;
            }
            if (id != "study" && id != "studio") throw new ArgumentError("Unknown activity");
            var info:Array = StoryData.events.activities[id];
            var count:int = id == "study" ? player.study : player.studio;
            return {title:info[0], line:id == "study" ? "摊开桌上的笔记。自习三次，可以试着从电台底噪里辨认远方的呼号。" :
                "合上录音室的门。两段音效加上三条钟声线索，就能在直播时邀请大家一起补上第七声。",
                choices:[[info[0] + "，度过这个时段。", info[1 + Math.min(count, 2)], 0, 0, "理"]]};
        }

        public function choose(id:String, index:int):String {
            var event:Object = scene(id);
            if (index < 0 || index >= event.choices.length) throw new ArgumentError("Invalid choice");
            var option:Array = event.choices[index];
            if (id == "study") player.study++;
            else if (id == "studio") player.studio++;
            else friends[id].remember(option);
            player.traits[option[4]]++;
            history.push({id:id, index:index, title:event.title, choice:option[0]});
            return option[1];
        }

        public function available():Array {
            if (!finale) return [];
            var list:Array = [];
            for each (var id:String in StoryData.cast)
                if (friends[id].close) list.push(id);
            var both:Boolean = friends.emilia.stats.familiarity > 0 && friends.lin.stats.familiarity > 0;
            if (player.clues.length == 3 && (both || player.studio >= 2)) list.push("signal");
            if (player.study >= 3) list.push("study");
            if (tapes.length == StoryData.rooms.length) list.push("time");
            if (countEcho("kind") == StoryData.rooms.length) list.push("chorus");
            if (countEcho("mute") == StoryData.rooms.length) list.push("quiet");
            list.push("solo");
            return list;
        }

        public function save():String {
            var actions:Array = [];
            for each (var entry:Object in history) actions.push([entry.id, entry.index]);
            return JSON.stringify({version:1, room:world.room, x:player.x, y:player.y,
                actions:actions, clues:player.clues, tapes:tapes, echoes:echoes});
        }

        public static function restore(raw:String):NarrativeEngine {
            if (!raw || raw.length > 4096) return null;
            try {
                var obj:Object = JSON.parse(raw);
                if (!obj || obj.version !== 1 || !(obj.actions is Array) || obj.actions.length > 6 ||
                    !(obj.clues is Array) || obj.clues.length > 3 || StoryData.rooms.indexOf(obj.room) < 0) return null;
                var game:NarrativeEngine = new NarrativeEngine();
                if (obj.hasOwnProperty("echoes")) {
                    if (!obj.echoes || obj.echoes is Array || typeof obj.echoes != "object") return null;
                    for (var key:String in obj.echoes) {
                        if (StoryData.rooms.indexOf(key) < 0 ||
                            (obj.echoes[key] !== "kind" && obj.echoes[key] !== "mute")) return null;
                        game.echoes[key] = obj.echoes[key];
                    }
                }
                // Earlier saves predate the radio. Missing tapes are an empty collection.
                if (obj.hasOwnProperty("tapes")) {
                    if (!(obj.tapes is Array) || obj.tapes.length > StoryData.rooms.length) return null;
                    for each (var room:* in obj.tapes) {
                        if (StoryData.rooms.indexOf(room) < 0 || game.tapes.indexOf(room) >= 0) return null;
                        game.tapes.push(room);
                    }
                }
                for each (var a:* in obj.actions) {
                    if (!(a is Array) || a.length != 2 || !(a[0] is String) || !(a[1] is int)) return null;
                    game.choose(a[0], a[1]);
                }
                for each (var clue:* in obj.clues) {
                    if (StoryData.rooms.indexOf(clue) < 0 || game.player.clues.indexOf(clue) >= 0) return null;
                    game.player.clues.push(clue);
                }
                game.travel(obj.room);
                if (!(obj.x is int) || !(obj.y is int)) return null;
                // An older player may have stood on a tile now occupied by an echo.
                if (!obj.hasOwnProperty("echoes") && game.world.tile(obj.x, obj.y) == "?") return game;
                if (!game.world.passable(obj.x, obj.y)) return null;
                game.player.x = obj.x;
                game.player.y = obj.y;
                return game;
            } catch (error:Error) {
                trace("[Save] Ignoring invalid save");
            }
            return null;
        }
    }
}
