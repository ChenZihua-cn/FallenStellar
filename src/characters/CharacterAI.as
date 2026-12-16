package characters {
    import core.StoryData;

    /** Deterministic local conversation. Only authored events may change route scores. */
    public final class CharacterAI extends CharacterBase {
        public var id:String;
        public var memories:Array = [];
        public var recent:Array = [];
        public var modelHistory:Array = [];
        public var mood:String = "好奇";

        public function CharacterAI(key:String) {
            super(StoryData.people[key].name);
            id = key;
            description = StoryData.people[key].voice;
            asciiArt = StoryData.people[key].ascii;
        }

        public function remember(option:Array):void {
            _stats.affection += option[2];
            _stats.trust += option[3];
            _stats.familiarity++;
            memories.push(option[0]);
            mood = option[2] == 0 ? "迟疑" : option[3] >= 2 ? "安心" : "雀跃";
        }

        public function get close():Boolean {
            return _stats.familiarity >= 3 && _stats.affection >= 6 && _stats.trust >= 4;
        }

        public function get impression():String {
            if (close) return "心动";
            return ["初识", "相识", "熟悉"][Math.min(2, _stats.familiarity)];
        }

        override public function getDialogue(context:String):String {
            var topic:String = "other";
            if (/记得|上次|还记|刚才/.test(context)) {
                if (recent.length) return "刚才你说「" + recent[recent.length - 1].ask.slice(0, 26) + "」。我还在想这句话。";
                if (memories.length) return "我记得那次。你选了「" + memories[memories.length - 1] + "」";
            }
            if (/星|钟|夜空|流光/.test(context)) topic = "star";
            else if (/广播|电台|节目|录音|磁带|音乐/.test(context)) topic = "show";
            else if (/书|校刊|诗|猫/.test(context)) topic = "book";
            else if (/喜欢你|想你|约会|心动|爱你/.test(context)) topic = "love";
            else if (/加油|陪|别怕|没事|放心|安慰|一起|辛苦/.test(context)) topic = "care";
            var answer:String = StoryData.people[id].replies[topic][close || _stats.trust >= 4 ? 1 : 0];
            if (topic == "other" && mood == "迟疑") answer = "刚才我有点走神。你愿意再陪我坐一会儿吗？";
            if (recent.length && recent[recent.length - 1].answer == answer)
                return memories.length ? "你让我想起了那次。还记得吗？「" + memories[memories.length - 1] + "」" :
                    "要不要换个话题？比如，那座每天只响六次的钟楼。";
            return answer;
        }

        public function logChat(ask:String, answer:String, online:Boolean = false):void {
            recent.push({ask:ask, answer:answer});
            if (recent.length > 4) recent.shift();
            if (online) {
                modelHistory.push({ask:ask, answer:answer});
                if (modelHistory.length > 4) modelHistory.shift();
            }
        }
    }
}
