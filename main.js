// Чат-новелла с выбором ответов. Все участники 18+, сценарий без откровенной эротики.

const messagesEl = document.getElementById("messages");
const choicesEl = document.getElementById("choices");

// Можно заменить на путь к своей картинке-концовке
const endingImageUrl = "i.webp";

const dialogue = {
    start: {
        id: "start",
        messages: [
            { from: "her", text: "Ну привет. Опять пишешь мне ночью?" },
            { from: "you", text: "На твоей аватарке слишком сложно не написать." },
            { from: "her", text: "Ты явно умеешь начинать с комплиментов 😏" },
        ],
        choices: [
            {
                id: "start1",
                text: "Если честно, хотелось просто ещё раз тебя увидеть в онлайне.",
                next: "tease"
            },
            {
                id: "start2",
                text: "Я вообще-то культурный человек, просто интересно как у тебя дела.",
                next: "soft"
            }
        ]
    },
    tease: {
        id: "tease",
        messages: [
            { from: "her", text: "Серьёзно? Прям так и зависаешь в моём статусе 'онлайн'?" },
            { from: "you", text: "Иногда да. Нравится, как ты отвечаешь." },
            { from: "her", text: "Опасное заявление. Я могу начать отвечать ещё чаще." },
        ],
        choices: [
            {
                id: "tease1",
                text: "Это угроза или обещание?",
                next: "flirty_path"
            },
            {
                id: "tease2",
                text: "Ты и так пишешь больше всех в моих чатах.",
                next: "friend_path"
            }
        ]
    },
    soft: {
        id: "soft",
        messages: [
            { from: "her", text: "У меня всё нормально. Немного устала, но твой ник в уведомлениях повеселил." },
            { from: "you", text: "Вот моя скрытая миссия — улучшать тебе настроение." },
            { from: "her", text: "Тогда продолжай, миссия ещё не выполнена." },
        ],
        choices: [
            {
                id: "soft1",
                text: "Расскажи, что за день был. Я послушаю.",
                next: "friend_path"
            },
            {
                id: "soft2",
                text: "Могу прислать дурацкий мем, но есть вариант получше — поговорим про твою новую аву.",
                next: "flirty_path"
            }
        ]
    },
    flirty_path: {
        id: "flirty_path",
        messages: [
            { from: "her", text: "Опять про аву? Ты точно на неё смотришь дольше положенного." },
            { from: "you", text: "Не виноват, что ты умеешь хорошо получаться на фото." },
            { from: "her", text: "Это ты ещё мои неудачные кадры не видел." },
        ],
        choices: [
            {
                id: "flirt1",
                text: "Уверен, даже 'неудачные' выглядят лучше, чем у большинства людей удачные.",
                next: "ending_good"
            },
            {
                id: "flirt2",
                text: "Главное, что мне нравится, как ты смеёшься на этих фото.",
                next: "ending_warm"
            }
        ]
    },
    friend_path: {
        id: "friend_path",
        messages: [
            { from: "her", text: "Иногда кажется, что ты единственный, кто реально слушает, а не ждёт своей очереди говорить." },
            { from: "you", text: "Может, потому что ты интереснее большинства." },
            { from: "her", text: "С такими фразами ты точно не останешься в френдзоне случайно." },
        ],
        choices: [
            {
                id: "friend1",
                text: "Я и не планировал там задерживаться.",
                next: "ending_warm"
            },
            {
                id: "friend2",
                text: "Френдзона с тобой тоже звучит неплохо, но я за апгрейды.",
                next: "ending_good"
            }
        ]
    },
    ending_good: {
        id: "ending_good",
        messages: [
            { from: "her", text: "Ладно, хватит на сегодня скромности." },
            { from: "her", text: "Считай, ты официально в списке людей, с кем хочется делиться чем-то личным." },
            { from: "you", text: "Повезло же мне сегодня открыть этот чат." },
        ],
        ending: {
            type: "good",
            text: "Она присылает тебе фото, которым делится только с теми, кому доверяет. Ты понимаешь, что диалог определённо пошёл в правильную сторону.",
        }
    },
    ending_warm: {
        id: "ending_warm",
        messages: [
            { from: "her", text: "С тобой удивительно спокойно общаться." },
            { from: "her", text: "Редко кто умеет так поддерживать тон между шуткой и серьёзностью." },
            { from: "you", text: "Видимо, наш чат — моё новое любимое место." },
        ],
        ending: {
            type: "warm",
            text: "Вы переписываетесь ещё долго, уходя в личные темы и планы на встречу. Кажется, этот диалог — только начало.",
        }
    },
};

function appendMessage({ from, text }) {
    const div = document.createElement("div");
    div.classList.add("bubble");
    div.classList.add(from === "her" ? "from-her" : "from-you");
    div.textContent = text;
    messagesEl.appendChild(div);
    messagesEl.scrollTop = messagesEl.scrollHeight;
}

function clearChoices() {
    choicesEl.innerHTML = "";
}

function showChoices(choices, nextNodeId) {
    clearChoices();
    choices.forEach((choice, index) => {
        const btn = document.createElement("button");
        btn.classList.add("choice-btn");
        if (index === 0) btn.classList.add("primary");
        btn.textContent = choice.text;
        btn.onclick = () => {
            clearChoices();
            appendMessage({ from: "you", text: choice.text });
            setTimeout(() => runNode(choice.next), 350);
        };
        choicesEl.appendChild(btn);
    });
}

function runNode(id) {
    const node = dialogue[id];
    if (!node) return;

    let delay = 0;
    node.messages.forEach((m, index) => {
        delay += index === 0 ? 200 : 450;
        setTimeout(() => {
            appendMessage(m);
        }, delay);
    });

    if (node.choices) {
        delay += 500;
        setTimeout(() => {
            showChoices(node.choices);
        }, delay);
    } else if (node.ending) {
        delay += 700;
        setTimeout(() => {
            appendMessage({ from: "her", text: node.ending.text });
            if (endingImageUrl) {
                const wrapper = document.createElement("div");
                wrapper.classList.add("ending-image");
                const img = document.createElement("img");
                img.src = endingImageUrl;
                img.alt = "";
                wrapper.appendChild(img);
                messagesEl.appendChild(wrapper);
                messagesEl.scrollTop = messagesEl.scrollHeight;
            }
        }, delay);
    }
}

function startGame() {
    messagesEl.innerHTML = "";
    clearChoices();
    runNode("start");
}

startGame();

