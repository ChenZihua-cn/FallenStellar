package core {
    import characters.CharacterAI;
    import flash.events.*;
    import flash.net.*;
    import flash.utils.Timer;

    /** No credentials in the client. A failed request is always safe to cancel or retry. */
    public final class ChatBridge {
        private var loader:URLLoader;
        private var timer:Timer;
        private var done:Function;

        public function ChatBridge() {}

        public function ask(actor:CharacterAI, game:NarrativeEngine, line:String, callback:Function):void {
            cancel();
            done = callback;
            var request:URLRequest = new URLRequest("http://127.0.0.1:39107/chat");
            request.method = URLRequestMethod.POST;
            request.contentType = "application/json";
            request.data = JSON.stringify({actor:actor.id, text:line, memory:actor.memories,
                history:actor.modelHistory, mood:actor.mood, bond:actor.impression, style:game.player.style,
                scene:game.scene(actor.id).line, day:game.day + 1});
            loader = new URLLoader();
            loader.addEventListener(Event.COMPLETE, accept);
            loader.addEventListener(IOErrorEvent.IO_ERROR, fail);
            loader.addEventListener(SecurityErrorEvent.SECURITY_ERROR, fail);
            timer = new Timer(14000, 1);
            timer.addEventListener(TimerEvent.TIMER_COMPLETE, fail);
            timer.start();
            try { loader.load(request); }
            catch (ignored:Error) { resolve(""); }
        }

        private function accept(e:Event):void {
            if (e.currentTarget != loader) return;
            var s:String = "";
            try {
                var data:Object = JSON.parse(loader.data);
                if (data.reply is String) s = data.reply.replace(/\s+/g, " ").slice(0, 84);
            } catch (ignored:Error) {}
            resolve(s);
        }

        private function fail(e:Event):void {
            if (e.currentTarget == loader || e.currentTarget == timer) resolve("");
        }

        private function resolve(s:String):void {
            var callback:Function = done;
            cancel();
            if (callback != null) callback(s);
        }

        public function cancel():void {
            done = null;
            if (timer) {
                timer.stop();
                timer.removeEventListener(TimerEvent.TIMER_COMPLETE, fail);
                timer = null;
            }
            if (loader) {
                loader.removeEventListener(Event.COMPLETE, accept);
                loader.removeEventListener(IOErrorEvent.IO_ERROR, fail);
                loader.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, fail);
                try { loader.close(); } catch (ignored:Error) {}
                loader = null;
            }
        }
    }
}
