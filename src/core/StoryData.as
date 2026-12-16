package core {
    /** Embedded UTF-8 data works from a local SWF without filesystem or network access. */
    public final class StoryData {
        [Embed(source="../../assets/data/characters.json", mimeType="application/octet-stream")]
        private static const People:Class;
        [Embed(source="../../assets/data/dialogues.json", mimeType="application/octet-stream")]
        private static const Script:Class;
        [Embed(source="../../assets/data/events.json", mimeType="application/octet-stream")]
        private static const Schedule:Class;

        public static const people:Object = JSON.parse(new People().toString());
        public static const lines:Object = JSON.parse(new Script().toString());
        public static const events:Object = JSON.parse(new Schedule().toString());
        public static const rooms:Array = ["campus", "library", "classroom"];
        public static const cast:Array = ["emilia", "lin"];
        public static const endings:Array = ["emilia", "lin", "signal", "study", "solo", "time", "chorus", "quiet"];
    }
}
