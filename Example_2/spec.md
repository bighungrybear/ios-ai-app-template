# Spec: BJJ Drill Sergeant

This file says **what** to build. [playbook.md](playbook.md) says how. Every requirement has a number, such as R4.2. Plans, tests and reports refer to these numbers. Never renumber or reuse one: a new requirement gets the next free number in its section.

## 1. The app

- **R1.1** An iPhone app that helps people find and do drills and workouts that condition them for Brazilian Jiu-Jitsu (BJJ).
- **R1.2** Names: display name "BJJ Drill Sergeant"; project, target, scheme and source folder `BJJDrillSergeant`; bundle ID `com.example.bjjdrillsergeant`. The app goes in `Example_2/BJJDrillSergeant/`.
- **R1.3** iPhone only, portrait only, dark appearance only, iOS 17.6 or later, English only.
- **R1.4** No accounts, no server and no third-party packages. The app uses the internet only to load video pictures and open videos.

## 2. Content

- **R2.1** There are 18 exercises in six workouts, two workouts per level. They are built into the app and cannot be edited.

| Level | Workout | Cover image | Summary | Exercises, in order |
|---|---|---|---|---|
| Beginner | Mat Basics | `mat-basics.png` | The movements every escape is built on. | 1, 2, 3 |
| Beginner | Rolling Basics | `rolling-basics.png` | Learn to roll safely and move on all fours. | 4, 5, 6 |
| Intermediate | Scramble Flow | `scramble-flow.png` | Turn, sit through and come out on top. | 7, 8, 9 |
| Intermediate | Pass and Defend | `pass-and-defend.jpeg` | Guard passing speed, takedown defense and strength. | 10, 11, 12 |
| Advanced | Inversion and Grip | `inversion-and-grip.jpeg` | Upside-down movement and a grip that lasts. | 13, 14, 15 |
| Advanced | Fight Pace | `fight-pace.jpeg` | Power and stamina for hard rounds. | 16, 17, 18 |

- **R2.2** Each exercise has a name, an amount per round, minutes, an intensity, a one-sentence description, a YouTube video and the video's channel name:

| # | Exercise | Amount | Minutes | Intensity | Description | Video ID | Shape | Channel |
|---|---|---|---|---|---|---|---|---|
| 1 | Shrimping (Hip Escape) | 10 reps per side | 5 | 5 | From your back, push off your feet and slide your hips away to make space. | `uDO5hRQRqF4` | wide | TMAANZ |
| 2 | Bridge (Upa) | 10 reps per side | 5 | 5 | Plant your heels and drive your hips up and over one shoulder. | `d7ZQzwka_6I` | tall | COACH ZAKE |
| 3 | Technical Stand-Up | 8 reps per side | 5 | 5 | Post one hand, guard your face with the other, and stand up without giving up your base. | `ln9qevg_qXE` | tall | Ares East Mesa BJJ |
| 4 | Forward Shoulder Roll | 5 reps per side | 4 | 5 | Tuck your chin and roll from one shoulder to the opposite hip, keeping your head off the mat. | `2bxPVkBnYMI` | tall | Michael Foley's Academy of Martial Arts |
| 5 | Backward Shoulder Roll | 3–5 reps per side | 4 | 5 | Turn your head to one side and roll back over your shoulder, never over your neck. | `jjs0taVQstM` | tall | Dustin Brown |
| 6 | Bear Crawl | 30–45 seconds | 4 | 8 | Crawl with your knees just off the floor, moving opposite hand and foot together. | `-9L3rTrYo4Q` | tall | Crossrope Jump Ropes |
| 7 | Granby Roll | 8–10 reps per side | 5 | 5 | From your knees, roll across your shoulders and come back to your knees. | `SG_BObqKG0o` | tall | JiuJitsu FLO |
| 8 | Sit-Through | 10–12 reps, alternating | 5 | 5 | From all fours, kick one leg through to the opposite side and sit to your hip. | `VdaJ-ypPXm8` | tall | Gracie Barra Leeds |
| 9 | Hip Heist | 8–10 reps per side | 5 | 5 | Post a hand, lift your hips and switch them over to face the mat. | `o0botDe4pUc` | tall | JiuJitsu FLO |
| 10 | Leg Drag Drill | 45–60 seconds | 6 | 5 | Pull the legs across your body and step in tight. Train it with a partner, or walk through the steps alone. | `OP7F_c-a6VA` | tall | Gracie Barra Jiu-jitsu |
| 11 | Sprawl | 10–15 reps | 5 | 8 | Shoot your legs back and drop your hips to stop a takedown, then return to your stance. | `Jvo7eMR09yw` | tall | Jiu Jitsu Five-O |
| 12 | Turkish Get-Up | 3–5 reps per side | 8 | 8 | Stand up from your back and lie down again with a kettlebell locked out overhead. | `ktdD5SEhDfc` | tall | Sven Koch |
| 13 | Inverted Shoulder Walk | 30–45 seconds | 4 | 5 | From your back with your hips high, walk backward on your shoulders, keeping weight off your neck. | `89e_eQAgBIs` | tall | Coach Matt Lindland |
| 14 | Berimbolo Drill | 8–12 reps per side | 6 | 5 | Roll onto your shoulders and spin your hips under toward the back. Train it with a partner, or practice the spin alone. | `Y6463Y4-S_A` | wide | BJJ Fanatics |
| 15 | Towel Pull-Up | 6–10 reps | 6 | 8 | Hang a towel or gi over a bar, grip the cloth and pull your chest toward your hands. | `rGpRoe7mzTo` | tall | NBS Fitness |
| 16 | Kettlebell Swing | 15–20 reps | 6 | 8 | Hinge at your hips and snap them forward to swing the kettlebell to chest height. | `bDCeXbMJVNs` | wide | Zack Henderson |
| 17 | Burpee Sprawl | 10–15 reps | 6 | 10 | Put your hands down, jump your legs back into a sprawl, then spring back to your feet. | `iJEL4wf_O3U` | wide | Dimitri Giankoulas |
| 18 | Shadow Wrestling | 1–3 minutes | 8 | 10 | Move in a low stance without stopping, mixing level changes, fakes, shots and sprawls. | `AdU9T_YldUA` | wide | Cary Kolat |

- **R2.3** An exercise's video is `https://www.youtube.com/watch?v=<Video ID>`. Its picture is `https://i.ytimg.com/vi/<Video ID>/hqdefault.jpg`, loaded when it is shown. Never store these pictures in the project: they belong to the video creators.
- **R2.4** The pictures are 480 × 360 and are larger than the video in them. Show only the video's part:
  - *tall* video: the middle 9:16 strip, full height. The sides are a blurred copy.
  - *wide* video: the middle 16:9 band, full width. Above and below it are black bars. Exercises 14 and 18 also have black bars at the sides, 60 px and 6 px wide on each side; cut those off too.

  A frame may trim this part further to fill its shape. A blurred side or a black bar must never show.
- **R2.5** While a picture loads, or when there is no internet, show a placeholder in the same space. The rest of the app works offline.
- **R2.6** The app's own images are in `Example_2/images/`: the six cover images named in R2.1, the Home banner `home-banner.jpeg` and the app icon `app-icon.png`. Add them to the app's asset catalog. They may be scaled down there, but the files in `Example_2/images/` stay unchanged. If `app-icon.png` is missing, build the app without an icon and say so in the final report.
- **R2.7** Every exercise is done for three rounds. *Minutes* is an estimate for all three rounds with rest. A workout's or routine's minutes are the sum of its exercises.
- **R2.8** Calories are an estimate: for each exercise, intensity × weight in kg × minutes ÷ 60, added up and then rounded to the nearest 5, with halves rounded up. The weight comes from the profile (section 12), or is 75 kg if none is set. At 75 kg, Mat Basics is 95 kcal, Pass and Defend is 170 kcal and Fight Pace is 235 kcal. The intensity is never shown.
- **R2.9** Minutes and calories are shown as "15 min" and "95 kcal".

## 3. Tabs

- **R3.1** Four tabs, in this order: Home, Workouts, Routines, Log. The app opens on Home.
- **R3.2** Each tab keeps its own navigation stack: switching tabs and coming back shows the screen you left.
- **R3.3** The tab bar is visible on every screen except in the create-routine flow (section 8).
- **R3.4** The first screen of each tab has a search button and a profile button at the top right. They open Search (section 10) and Profile (section 12) in that tab.

## 4. Home

- **R4.1** Shows "Hi, <name>" when the profile has a name and the app name when it does not, the line "Drill. Sweat. Repeat." and the Home banner.
- **R4.2** Tapping the banner opens the Workouts tab.
- **R4.3** Below it, "Recommended" shows one workout per level: Mat Basics, Scramble Flow and Fight Pace. Each shows its cover image, name, minutes, calories and favorite star. Tapping one opens its workout screen in the Home tab.

## 5. Workouts

- **R5.1** A filter with Beginner, Intermediate and Advanced. One is always selected, Beginner at first.
- **R5.2** Below it, the workouts of that level as cards: cover image, name, summary, minutes, calories, number of exercises and favorite star. Tapping one opens its workout screen.

## 6. Workout screen

- **R6.1** Shows the cover image, name, level, summary, minutes, calories, favorite star, "3 rounds" and the exercises in order, each with its picture, name, amount and minutes. Tapping an exercise opens its exercise screen.
- **R6.2** A "Finish workout" button adds one entry to the log (section 9) with the current date and time. It then shows "Saved to your log" near the button, and VoiceOver reads it. The button stays available, and each later tap adds another entry. A tap less than 1 second after the last counted tap is ignored, so a double tap adds one entry. Routines (R6.3) work the same way.
- **R6.3** The same screen shows the user's own routines. A routine has no cover image, level, summary or favorite star, so it uses its first exercise's picture and leaves out the rest.

## 7. Exercise screen

- **R7.1** Shows the exercise's picture, large, with a play symbol, and its name, amount, "3 rounds", minutes, calories, description, "Video by <channel>" and favorite star.
- **R7.2** Tapping the picture or the name opens the video in the YouTube app, or in the browser if YouTube is not installed. The app has no video player of its own.

## 8. Routines

- **R8.1** The Routines tab lists the user's own routines, newest first: name, minutes, calories and number of exercises. When there are none, it says so and offers the create button.
- **R8.2** A create button opens a full-screen flow with two steps:
  1. **Pick exercises:** all 18, grouped by level. Tap to add or remove. The order of tapping is the order in the routine. Next is available once at least one is picked.
  2. **Name and save:** a name field and the picked exercises in order. Save is available once the name has at least one character that is not a space. Spaces at the ends are removed. The limit is 40 characters.
- **R8.3** Back returns to step 1 with everything kept. Cancel, available in both steps, closes the flow and saves nothing. Saving closes the flow, and the new routine is first in the list.
- **R8.4** Tapping a routine opens it in the workout screen (R6.3).
- **R8.5** A routine can be deleted from the list, after a confirmation. Its entries in the log stay. Routines cannot be edited.

## 9. Log

- **R9.1** A calendar of one month, opening on the current month, with buttons for the previous and next month. It cannot go past the current month. Weeks start on the day set on the device.
- **R9.2** Days with at least one finished workout are marked, and today stands out.
- **R9.3** Below it, the finished workouts of the month shown, newest first: name, date, time, minutes and calories. Tapping a day shows only that day; tapping it again shows the whole month.
- **R9.4** When there is nothing to show, it says so.
- **R9.5** An entry keeps the workout's name, minutes and calories from the time it was finished, even if the routine is deleted or the weight in the profile changes later. Entries cannot be edited or deleted.

## 10. Search

- **R10.1** A search field, ready for typing, and a filter with All, Workouts and Exercises. All is selected at first.
- **R10.2** Searches the names, summaries and descriptions of the built-in workouts and exercises, and the names of the user's routines. Routines count as workouts in the filter. Upper and lower case and accents make no difference. A result must contain every word typed, in any order.
- **R10.3** Results update while typing. Names that match come first, then the order of section 2, with routines after the built-in workouts.
- **R10.4** Before anything is typed, it shows everything in the chosen filter. When nothing matches, it says so.
- **R10.5** Tapping a result opens its workout or exercise screen.

## 11. Favorites

- **R11.1** Built-in workouts and exercises have a star: lime when it is a favorite, white when it is not. Tapping it adds or removes the favorite and does nothing else. Every place that shows the same item changes at once.
- **R11.2** The star is on workout cards, the workout screen, the exercise screen, search results and the Favorites screen.
- **R11.3** The Favorites screen, opened from Profile, lists the favorites, last added first, with a filter: All, Workouts and Exercises. Tapping one opens it. When there are none, it says so.

## 12. Profile

- **R12.1** At the top, Profile shows:
  - the profile's name, or "Your profile" when no name is set;
  - a circle with the name's first letter in upper case, or a person symbol when no name is set;
  - three numbers: the weight, in the unit of R12.3, or "–" when none is set; the number of workouts finished; and the total minutes trained, shown as in R2.9. The last two count every entry in the log, not only the month shown, each with the minutes it kept (R9.5).
- **R12.2** Below it, two rows: Edit profile and Favorites.
- **R12.3** Edit profile has a name (up to 40 characters) and a weight. Both are optional. The weight is entered and shown in kg or lb, following the device's measurement setting, and must be 30 to 250 kg. Save is not available while the weight is not valid.
- **R12.4** Saving goes back to Profile. Calories change everywhere except in the log (R9.5).
- **R12.5** The profile stays on the device. There is no photo, email, sign-in or log out.

## 13. Saved data

- **R13.1** Routines, the log, favorites and the profile are saved on the device and are still there after the app is closed and reopened.
- **R13.2** If saved data cannot be read, the app still opens and treats it as empty.
- **R13.3** Nothing else is saved.

## 14. Look

- **R14.1** The look comes from this Figma kit: <https://www.figma.com/design/yRyyHIGEZJLpEqk28sz2AQ/>. Follow only the frames below and ignore the kit's other frames. Each frame shows its screen's layout, spacing, shapes and where each color goes. The color values are in R14.3, and R14.2 decides when the spec and a frame disagree.

| Screen | Frame | Node ID |
|---|---|---|
| Home | 5 - A - Home | `3180:754` |
| Workouts | 7.1.1 - A - Beginner | `3027:2839` |
| Workout screen | 7.1.1.1 - A - Beginner | `3175:3923` |
| Exercise screen | 7.1.1.1 - B | `3202:5152` |
| Create routine, step 1 | 7.1.2 - A - Create your own routine | `3202:4764` |
| Create routine, step 2 | 7.1.2 - B - Create your own routine | `3242:4502` |
| Log | 7.2.1 - A - Workout logs | `3115:4055` |
| Search | 6.3.1 - A - All Search | `3184:6450` |
| Favorites | 6.1.2 - A - Favorites | `3186:5727` |
| Profile | 6.1 - A - Profile | `3178:4438` |
| Edit profile | 6.1.1 - A - Profile | `3186:4543` |
| Colors, buttons, cards | Design System page | `1:422` |

- **R14.2** If this spec and the kit disagree, the spec decides what is on a screen and how it behaves, and the kit decides how it looks. Leave out kit elements this spec does not mention, such as notifications, nutrition, articles, charts, the profile photo and videos that play in the app.
- **R14.3** Colors: background `#232323`, purple `#896CFE`, light purple `#B3A0FF`, lime `#E2F163`, white `#FFFFFF`.
- **R14.4** Icons and text on purple and light purple are white, as in the kit, including the tab bar and the light purple bands. This is a deliberate design choice: keep them white even though white on light purple has low contrast, and do not switch to dark text or a darker background to raise it. The selected tab must still be easy to tell from the others.
- **R14.5** Use the system font, with the kit's sizes and weights as a guide. Text grows with the device's text size setting, and no text is cut off at the largest non-accessibility size.
- **R14.6** Do not put the kit's photos, icons or logo in the project. Use SF Symbols for icons.
- **R14.7** The Routines tab has no frame of its own. Use the card style of the Workouts frame.
- **R14.8** Every button and image that does something has a VoiceOver label.

## 15. Done when

- **R15.1** Unit tests cover the rules in sections 2 and 5 to 13, including saving and reading back, minutes and calories, search, the calendar and dates (with a fixed clock and calendar), and the video and picture links.
- **R15.2** UI tests cover: opening a workout and an exercise from Workouts; finishing a workout and seeing it in the Log; creating a routine and seeing it after a relaunch; deleting one; searching and opening a result; adding a favorite and finding it in Favorites; and setting a name in the profile and seeing it on Home. UI tests do not open YouTube and do not need the internet.
- **R15.3** The app builds without compiler warnings, and all tests pass.
- **R15.4** `README.md` in the app's folder explains in under a page how to run the app and its tests, and where its main parts are.
