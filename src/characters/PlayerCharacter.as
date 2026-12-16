package characters {
    public final class PlayerCharacter extends CharacterBase {
        public var x:int;
        public var y:int;
        public var study:int;
        public var studio:int;
        public var traits:Object = {"听":0, "心":0, "理":0};
        public var clues:Array = [];

        public function PlayerCharacter() {
            super("你");
        }

        public function get style():String {
            var best:int = Math.max(traits["听"], traits["心"], traits["理"]);
            if (!best) return "初来乍到";
            if (traits["听"] == best) return "善于倾听";
            return traits["心"] == best ? "坦率热忱" : "细致务实";
        }
    }
}
