# GradeUp

GradeUp is a Flutter GPA calculator for Android and iOS. Enter scores and credits, compare semesters and estimate the average you need to reach a target GPA. You can use the calculator offline without an account.

## Run locally

Use a Flutter SDK that includes Dart 3.13.2 or a compatible later 3.x version. Start an Android emulator or connect a phone. On a Mac with Xcode, you can start the iOS Simulator with this command.

```sh
open -a Simulator
```

Open the GradeUp folder containing `pubspec.yaml` and run the following commands.

```sh
flutter pub get
flutter run
```

## How GPA is calculated

GradeUp converts each score to grade points, multiplies those points by the course credits and divides the total by the number of credits.

| Subject | Score | Credits | Weighted points |
| --- | ---: | ---: | ---: |
| iOS | 95 | 5 | 4.00 × 5 = 20.00 |
| Android | 90 | 5 | 3.67 × 5 = 18.35 |
| English | 80 | 3 | 3.00 × 3 = 9.00 |

These three courses give a **GPA of 3.64** (47.35 ÷ 13). To reach 3.50 with seven credits remaining, you need an average of at least 3.24 over those credits, rounded up to two decimal places.

Every entry counts. If a retake replaces an earlier grade, tap the original subject and edit its score to avoid counting the course twice. GradeUp uses a [Kazakhstan grading scale](https://adilet.zan.kz/rus/docs/V1800017657). Your university’s official calculation may differ.

## Try it out

1. Add the three subjects above and check the GPA on the dashboard.
2. Tap a star, then open **Предметы → Любимые**. The filter changes which subjects you see. Your GPA still includes all subjects.
3. Edit a score and check the semester statistics and target estimate.
4. Change the theme, close the app completely and reopen it. Check that your subjects, favorites and theme are still there.

## How it works

- [main.dart](lib/main.dart) loads saved preferences before the first screen appears.
- [Subject](lib/models/subject.dart) defines the grade conversion and credit-weighted GPA calculation.
- [GpaStore](lib/providers/gpa_store.dart) saves subjects as JSON in SharedPreferences. It uses Provider and ChangeNotifier to update the [screens](lib/screens/) and [cards](lib/widgets/cards.dart) after an edit.
- [The catalog service](lib/services/catalog.dart) uses HTTP to request up to 100 English subject suggestions from [OpenAlex](https://openalex.org/). Only this optional lookup needs internet access. It sends no student grades or profile details. If the request fails, retry or enter a subject manually.

GradeUp is an independent student project with no connection to university records.

## Checks

```sh
flutter analyze
flutter test
```
