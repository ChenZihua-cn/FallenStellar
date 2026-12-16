package core {
    import flash.net.SharedObject;
    import flash.net.SharedObjectFlushStatus;

    /** Keep a session copy even if disk storage is disabled. */
    public final class SaveBook {
        private var disk:SharedObject;
        private var raw:String;
        public var archive:Array = [];
        public var music:Boolean = true;
        public var persistent:Boolean;

        public function SaveBook() {
            try {
                disk = SharedObject.getLocal("FallenStellar_v1");
                if (disk.data.run is String) raw = disk.data.run;
                if (disk.data.unlocked is Array) {
                    for each (var id:String in StoryData.endings)
                        if (disk.data.unlocked.indexOf(id) >= 0) archive.push(id);
                }
                music = disk.data.music !== false;
                persistent = true;
            } catch (error:Error) {
                disk = null;
            }
        }

        public function load():NarrativeEngine { return NarrativeEngine.restore(raw); }

        public function save(game:NarrativeEngine = null):Boolean {
            if (game) raw = game.save();
            persistent = false;
            if (disk) {
                try {
                    disk.data.run = raw;
                    disk.data.unlocked = archive.concat();
                    disk.data.music = music;
                    persistent = disk.flush() == SharedObjectFlushStatus.FLUSHED;
                } catch (error:Error) { persistent = false; }
            }
            return persistent;
        }
    }
}
