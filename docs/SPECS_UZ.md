# Song of Distress — Xususiyatlar spetsifikatsiyasi

- **O'yin ichidagi nomi:** `Song of Distress`
- **Proshivka sarlavhasi (lor):** `Nythera`
- **Slot:** Operatsion tizim (OS)
- **Yadro:** `Militech Canto Mk.6`
- **Holat:** joriy funksiyalar va rejalashtirilgan balans o‘zgarishlari

## Asosiy parametrlar

| Parametr | Qiymati | Izoh |
| --- | --- | --- |
| Sozlash (Overclock) | Ha | Yadrodan meros qolgan |
| Asosiy RAM | 16 | Implantlar va perks hisobga olinmaydi |
| Skript uyalari | 10 | O'rnatilgan skript hisobga olinmaydi |
| O'rnatilgan skript | `Blackwall Gateway` | Blackwall sun'iy intellekti |
| Implantlardan RAM masshtabi | `×2` | OS slotidan tashqaridagi implantlarning mos doimiy RAM bonuslari ikki barobar oshiriladi |
| Implant limitiga bonus | `×2` eng yuqori darajali Berserk / Sandevistan | Rejalashtirilgan balans o‘zgarishi |

## Cyberware-EX bilan OS xususiyatlarini o‘zlashtirish

- Song of Distress o‘rnatilganida, slotlar tartibidagi birinchi boshqa OS donor bo‘ladi. Donor o‘rnatilgan holda qoladi va implant limitidan joy egallaydi.
- Donorning passiv bonuslari va noyob ta’sirlari bir marta qo‘llanadi. Sandevistan va Berserk odatiy faollashtirish shartlari, davomiyligi va qayta zaryadlanish vaqtini saqlaydi.
- Donor kiberdeka RAM, bufer, ichki skriptlar va o‘rnatilgan dasturlarni beradi. Uning dasturlari o‘z slotlarida tahrirlanadi. Song of Distress faol kiberdeka bo‘lib qoladi. Bir xil skriptlar uchun ustuvorligi yuqori bo‘lgan amal tanlanadi.
- Donorni olib tashlash yoki almashtirish o‘zlashtirilgan ta’sirlarni yangilaydi. Bu funksiya uchun Cyberware-EX kerak.

## Passivlar va qayta tiklanish

| Mexanika | Faollashtirish sharti | Ta'sir | TK |
| --- | --- | --- | --- |
| Past RAM | Joriy RAM 5 dan kam | Skript yuborish tezligi `+270%` | Yo'q (progam asosida) |
| Blackwall RAM qaytarishi | `Blackwall Gateway` tomonidan o'ldirilgan dushman | Yuborishda sarflangan RAMning `90%` qaytariladi | Yo'q |
| Ikki skript | Oddiy skriptni o'tkazish (`Blackwall Gateway` emas) | Tasodifiy o'rnatilgan skriptni yuborish `25%` ehtimoli (`Blackwall Gateway` dan bundan mustasna); proc takroriy proc chaqirmaydi | `45 s` |
| Favqulodda "Sinaps yonishi" | Mos hujumchining zarbasi V ning HPsini kamida `25%` dan `25%` dan pastga tushirsa | Hujumchiga "Sinaps yonishi" darhol avtomatik qo'llanadi | `55 s` |
| `Blackwall Contagion` | `Blackwall Gateway` orqali o'ldirish | `15 m` radiusda, `5` tagacha nishonga tarqaladi; har bir sakrash RAM sarflaydi | `120 s` |
| Favqulodda "So'kilish" | V ning aniqlanishi 50% dan oshsa | Aynan `1` ta aniqlayotgan dushmanga avto-o'tkazish "So'kilish" | `125 s` |
| `Dead Man's Switch` | V o'ladi → "Ikkinchi yurak" bilan tirilish | `0.4–0.6 s` kechikish → Kerenzikov ta'siri (va uning odatiy TK) → V ga hujum qilayotgan dushmanlarga `75 m` radiusda bepul `Blackwall Gateway` to'lqini | `150 s` |

## `Dead Man's Switch` uchun qat'iy shartlar

1. "Ikkinchi yurak" va istalgan darajadagi Kerenzikov o'rnatilgan bo'lishi kerak.
2. "Ikkinchi yurak", Kerenzikov va o'zi passivi TK da bo'lmasligi kerak.
3. Juftlikdagi implantlardan biri yetishmasa, passiv to'liq o'chiriladi.
4. `150 s` TK zanjir boshlanishida, `Blackwall Gateway` to'lqinidan oldin yechib olinadi.
5. Nishonlar faqat V ga qarshi jang qilayotgan dushman NPC lar, `75 m` radiusida (fuqarolar va tasodifiy piyodalarsiz).

## Kod uchun chegaraviy holatlar

- **`90%` ni yaxlitlash:** amaliy sarfning snapshotidan `Floor(spentRam * 0.9)` hisoblash.
- **`Blackwall Contagion` ni to'xtatish:** RAM yetmasa, zanjirni uzib, resursni manfiy qiymatga tushirmaslik.
- **Tasodifiy skript uchun uyalar:** Song of Distress va donor kiberdekaga o‘rnatilgan dasturlarni hisobga olish. Tanlashdan oldin `Blackwall Gateway`ni chiqarib tashlash.
- **Rushsiz Kerenzikov:** vaqt sekinlashuvini majburiy ravishda qo'llash va implantning oddiy TK sini alohida ishga tushirish.
- **TK taymerlari:** o'yin vaqtiga bog'lab, saqlash/yuklash qayta tiklanishni qayta o'rnatmasligi kerak.
