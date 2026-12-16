package ui {
    import characters.CharacterAI;
    import core.GameConfig;
    import core.NarrativeEngine;
    import core.StoryData;
    import flash.text.TextField;
    import flash.text.TextFieldType;

    public final class DialogueBox extends Page {
        public var input:TextField;

        public function DialogueBox(send:Function, game:NarrativeEngine, id:String, reply:String = "",
                                    chat:Boolean = false, online:Boolean = false, pending:Boolean = false) {
            super(send);
            var actor:CharacterAI = game.friends[id];
            var current:Object = chat || !reply ? game.scene(id) : game.history[game.turn - 1];
            var tint:uint = id == "lin" ? 0xFFB47F : 0xA8E0D4;
            backdrop(actor ? id : "studio", "right", game.turn % 2 != 0);
            label(chat ? "OFF AIR    /    PRIVATE" : "TRACK   0" + (reply ? game.turn : game.turn + 1) + "   /   " +
                (reply ? "ECHO" : "REC"), 608, 53, 16, tint, 260, MONO);
            button("back", "Esc   " + (reply && !chat ? "继续" : "返回"), 890, 48, 144, DIM, 16, 34, "right");
            label(chat ? "悄悄话" : current.title, 605, 101, 34, INK, 443, BOOK, 64);
            label(actor ? actor.name : game.world.data.name, 50, 551, 32, INK, 516, BOOK, 63);
            label(actor ? actor.impression + "    /    " + actor.mood + "      好感 " + actor.stats.affection +
                "   信赖 " + actor.stats.trust : "独白    /    " + game.phase, 53, 611, 17, tint, 494);
            const x:int = 608;
            if (chat) {
                var last:Object = actor.recent.length ? actor.recent[actor.recent.length - 1] : null;
                paragraph(last ? "你    " + last.ask : "聊聊星星、电台或旧书。", x, 161, 425, 68, 16, DIM);
                paragraph(reply || (last ? last.answer : "「嗯，我在听。」"), x, 232, 425, 174, 18, INK);
                if (!pending) {
                    input = label("", x, 419, 18, INK, 423, GameConfig.DEFAULT_FONT, 41);
                    input.type = TextFieldType.INPUT;
                    input.selectable = input.mouseEnabled = true;
                    input.maxChars = 32;
                    input.background = true;
                    input.backgroundColor = 0x1C2C35;
                    button("ok", "Enter   发送", x, 481, 201, tint);
                    button("ai", online ? "F2   关闭 AI" : "F2   开启 AI", 815, 481, 215, SUN, 17, 40, "right");
                }
                paragraph(online ? "AI 模式   /   发送时会将本句、最近四轮联网对话和剧情记忆交给已配置的模型。" :
                    "离线模式   /   对话仅在本次游玩中保留。开启 AI 需运行本机服务。", x, 556, 427, 102, 15, DIM);
                return;
            }
            paragraph(reply || current.line, x, 174, 429, 180, 19, INK, true);
            line(372, x, 421);
            if (reply) {
                paragraph("你选择了    " + current.choice, x, 402, 425, 98, 17, DIM);
                button("ok", game.finale ? "◆    走进直播间      Enter" : "◆    下一时段      Enter", x, 536, 421, SUN, 20);
            } else {
                for (var i:int = 0; i < current.choices.length; i++) {
                    button("pick:" + i, "0" + (i + 1) + "    " + current.choices[i][0], x, 392 + 52 * i, 461,
                        i ? INK : SUN, 17, 48);
                }
                if (actor) button("chat", "T     写一句悄悄话", x, 557, 385, tint, 17);
            }
            label(reply ? "选择已记录    /    空格显示全文" : "↑ ↓ 选择   Z 确认   X 返回    /    消耗一次行动", x, 617, 15, DIM, 428);
        }
    }
}
