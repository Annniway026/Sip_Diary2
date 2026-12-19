# SipDiary 2 art credits: soft-vinyl UI textures

Source: the creator stated on December 16, 2026 that these nine textures were **generated with OpenAI's GPT-6.3 Astra** on **December 15, 2026**. The prompt is recorded verbatim in [provenance/2026-12-15-soft-vinyl-prompt.md](provenance/2026-12-15-soft-vinyl-prompt.md). They were added in the December 16 UI integration ([handoff](../../agent-team/handoffs/2026-12-16-tech-to-qa-resin-ui.md)).

| File | Size (px) | Used by |
| --- | --- | --- |
| `harbor.png` | 1672 × 941 | `scripts/harbor_menu.gd` (title screen) |
| `control_faces.png` | 2048 × 948 | `scripts/harbor_menu.gd` (control faces) |
| `duo.png` | 1536 × 1024 | `scripts/city_idle.gd` (title idle animation) |
| `floor.png` | 1672 × 941 | `scripts/lounge.gd` (service room) |
| `fixtures.png` | 1448 × 1086 | `scripts/lounge.gd` (furniture and stations) |
| `people.png` | 1536 × 1024 | `scripts/lounge.gd` (characters) |
| `heads.png` | 1774 × 887 | `scripts/expressions.gd` (character expressions) |
| `inventory.png` | 1774 × 887 | `scripts/resin.gd` (ingredient and drink icons) |
| `toys.png` | 1254 × 1254 | `scripts/resin.gd` (props) |

`bartender_views.png` (1254 x 1254) was generated with OpenAI image generation on December 16, 2026 using `people.png` as the character reference. The atlas contains a right profile and a back view for each bartender. The game mirrors each right profile for the left view and keeps the original front art.

`service_row.png` (2164 × 727; preparation counter, sink and water dispenser) and `right_counters.png` (726 × 2167; Bar 5, Bar 6 and the register) were added on December 18 and 19, 2026 and are drawn by `scripts/lounge.gd`. The creator stated on December 19, 2026 that both were regenerated from the game's own earlier art asset sheets, to give the small counters, water dispenser, sink and the bar counter with the register the correct facing and projection, and that no other reference images were used. The Tech handoff records `service_row.png` as [OpenAI image generation](../../agent-team/handoffs/2026-12-18-tech-to-qa-service-row.md). The exact model and prompts of both files are not recorded.

**Terms.** OpenAI's [Terms of Use](https://openai.com/policies/terms-of-use/) say that, as between the user and OpenAI and as far as the law allows, the user owns the Output, and OpenAI assigns its rights in Output to the user. Output may not be unique. The [Service Terms](https://openai.com/policies/service-terms/) and usage policies also apply. Checked December 16, 2026; no model-specific clause was found. This is a summary, not legal advice.

**Style reference.** The prompt asks for a look "reminiscent of" *Overcooked*. The textures are new images, not copies of that game's assets; the GDD lists *Overcooked! 2* only as a design reference.

## How the textures were made

Recorded from the creator's account on December 16, 2026:

1. **Tool:** the image generation feature inside ChatGPT, with GPT-6.3 Astra selected. Not the API.
2. **Image 1 (outside reference):** a game start screen made with ChatGPT by **竹子 (Zhuzi)**, which the creator saw online in this post: <https://xhslink.com/o/9HNc0zBI9x>. The creator asked ChatGPT whether it could produce this effect.
3. **Image 2:** ChatGPT's first image, generated from Image 1.
4. **Final images:** generated with the prompt in [provenance/2026-12-15-soft-vinyl-prompt.md](provenance/2026-12-15-soft-vinyl-prompt.md), which uses Image 1 for "scene composition, character roles, and prop placement" and Image 2 for materials, lighting, colour and rendering. The creator then made small detail adjustments.

**Disclosure.** Image 1 is the work of 竹子 (Zhuzi). The prompt keeps its composition and core elements (seaside bar, two bartenders, circular window, radio, table lamp, recipe book, green table mat), so the title screen (`harbor.png`) follows that design closely. OpenAI's terms cover the creator's own Output, not 竹子's rights in Image 1. Credit 竹子 and the original post wherever the game is shown, or replace the title-screen composition before any distribution beyond the course.

Not recorded: which of the nine files used Image 1 directly versus only the shared style.

The earlier hand-drawn artwork is no longer used by the game; it and its provenance notes are in [design/sipdiary-art-source](../../design/sipdiary-art-source/README.md). Audio credits are in [audio/CREDITS.md](audio/CREDITS.md).
