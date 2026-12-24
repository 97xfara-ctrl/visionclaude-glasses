// Checks the wake word and pointing phrases on the build machine, before the app is built.
import Foundation

var failures = 0
func expect(_ name: String, _ ok: Bool) { print(ok ? "PASS" : "FAIL", name); if !ok { failures += 1 } }

for (heard, want) in [("Эй, Клод, что это?", "Что это?"), ("Клод посмотри", "Посмотри"), ("Эй Клод", ""),
                      ("Hey Claude, what is this", "What is this"), ("Привет, Клод! Прочитай", "Прочитай")] {
    expect("wake: \(heard)", WakeWord.stripWakeWord(heard, word: "Claude") == want)
}
for heard in ["Какая сегодня погода", "Клодетта звонила", "Эй, друг"] {
    expect("no wake: \(heard)", WakeWord.stripWakeWord(heard, word: "Claude") == nil)
}
for heard in ["Что это?", "Посмотри на вывеску", "Прочитай ценник", "Сколько стоит эта рубашка", "Что здесь написано", "Выключи ту лампу", "What is this"] {
    expect("camera on: \(heard)", HomeAssistantClient.pointsAtSomething(heard))
}
for heard in ["Какая сегодня погода", "Поставь таймер на пять минут", "Is it going to rain"] {
    expect("camera off: \(heard)", !HomeAssistantClient.pointsAtSomething(heard))
}
exit(failures == 0 ? 0 : 1)
