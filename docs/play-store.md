# Publishing on Google Play

Everything Google Play shows lives in this repository:

| What | Where |
|------|-------|
| Title, short and full description, per language | `fastlane/metadata/android/<locale>/*.txt` |
| What's new in the coming release, every language in one file | `stores/text/play/release_notes.txt` |
| Icon (512 x 512) and feature graphic (1024 x 500) | `fastlane/metadata/android/en-US/images/` |
| Phone, 7" and 10" screenshots, per language | `fastlane/metadata/android/<locale>/images/*Screenshots/` |
| Feature graphic, per language | `fastlane/metadata/android/<locale>/images/featureGraphic.png` |
| Contact email, website, default language | `fastlane/play/details.json` |
| Data safety answers, in Google's CSV template | `fastlane/play/data_safety.csv` |
| Privacy policy | `docs/privacy-policy.md` |

The icon is only in `en-US`; Google Play uses it for every language.

Two workflows send it to Google Play once the credentials below are set:

- **Release** (`release.yml`): a version tag on `main` builds the bundle signed
  with the upload key and uploads it with the release notes and the listing.
- **Google Play listing** (`play-listing.yml`): any change under
  `fastlane/metadata/android` or `fastlane/play` that reaches `main` updates
  the listing, details and Data safety, without a build. It can also be run by
  hand from the Actions tab.

Category, privacy policy URL, content rating, target audience, ads, app access
and financial features have no API and stay in the Play Console.

## Keeping it up to date

- **Text**: edit the `.txt` files. Limits: title 30 characters, short
  description 80, full description 4000, release notes 500.
- **Release notes**: rewrite `stores/text/play/release_notes.txt` for each
  release, one `<locale>` block per listing language, in the format the Play
  Console's release notes box takes, so the file can be pasted there as it is.
  The release workflow splits it with `tool/store_listing/release_notes.py`,
  which refuses a missing language or notes over 500 characters; run it
  yourself before a local `fastlane supply`.
- **Screenshots, icon, feature graphic**: regenerate them from the real app
  against a made-up household, in every listing language:

  ```bash
  tool/store_listing/render.sh
  ```

  The shots and their scroll positions are listed at the top of
  `tool/store_listing/store_screenshots_test.dart`; the household is
  `tool/store_listing/sample_household.dart`; captions and the household's
  names in each language are in `tool/store_listing/store_translations.dart`.
  Japanese and Chinese render with `/Library/Fonts/Arial Unicode.ttf`, which
  macOS ships. Seasonal decorations follow the
  date the shots are taken on. The icon comes from
  `assets/fireraccoon_logo_cute.png` and the feature graphic from
  `assets/fireraccoon_logo_super.png`, so a new logo there flows through.

- **A new app language**: add `fastlane/metadata/android/<locale>/` with the
  four text files, add its block to `stores/text/play/release_notes.txt`, add
  the language to
  `store_translations.dart`, render, and add the language under Manage
  translations in the Console once.
- **Data handling**: if the app starts sending data anywhere new, change the
  answers in `fastlane/play/data_safety.csv` and the privacy policy together.
- **By hand**: `python3 tool/store_listing/play_details.py
  ~/.keys/fireraccoon-play.json` sends the details and Data safety from your
  machine, and `fastlane supply` the rest (see `play-listing.yml`).

Commit the result and merge it to `main`; the listing workflow does the rest.

## One-time setup

The app exists in the Play Console as `io.github.kodsama.fireraccoon`. The steps
below follow the Console's dashboard from top to bottom.

### 1. Create the upload key

Google Play signs what users install with its own key (Play App Signing).
FireRaccoon signs what it uploads with an upload key that only you hold.

```bash
mkdir -p ~/.keys && chmod 700 ~/.keys
keytool -genkeypair -v -keystore ~/.keys/fireraccoon-upload.jks \
  -alias upload -keyalg RSA -keysize 4096 -validity 10000
chmod 600 ~/.keys/fireraccoon-upload.jks
```

keytool asks for one password: a PKCS12 keystore, its default, gives the key
the store's password, so both passwords below are that one. Store the file and
the password in your password manager. A lost upload key
can be reset through Play support, but it takes days.

For a local release build, create `android/key.properties` (ignored by git):

```properties
storeFile=/Users/you/.keys/fireraccoon-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Then `flutter build appbundle --release` writes a signed
`build/app/outputs/bundle/release/app-release.aab`.

### 2. Give CI the key

In GitHub, Settings, Secrets and variables, Actions, add these repository
secrets:

| Secret | Value |
|--------|-------|
| `ANDROID_KEYSTORE_BASE64` | output of `base64 -i ~/.keys/fireraccoon-upload.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | the keystore password |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | the same password again |

From the next tag on, the release's APK and AAB are signed with it.

### 3. Store listing (Grow, Store presence, Main store listing)

- App name, short and full description: paste from
  `fastlane/metadata/android/en-US/`.
- App icon, feature graphic, phone, 7-inch and 10-inch screenshots: upload from
  `fastlane/metadata/android/en-US/images/`, in file name order.
- Add the other languages under "Manage translations", one per folder:
  `fr-FR`, `sv-SE`, `pt-PT`, `ja-JP`, `zh-CN`.

Once step 9 is done, CI fills all of this in by itself; doing it by hand now
lets the first review start sooner.

**Store settings** (Store presence, Store settings): category **Finance**, tags
such as Budgeting and Personal finance, contact email and website
`https://github.com/kodsama/FireRaccoon`.

### 4. App content (Policy and programs, App content)

Answer each declaration as follows.

- **Privacy policy**: `https://github.com/kodsama/FireRaccoon/blob/main/docs/privacy-policy.md`
  (live once this branch is on `main`).
- **App access**: "All or some functionality is restricted". Add instructions:
  the app needs a Firefly III server. Give the reviewers a server reachable from
  the internet with sample data, its URL and a personal access token (Firefly
  III, Profile, OAuth, Personal access tokens). The quickest is the full stack
  in `docs/examples/compose.fireraccoon-firefly.yml` behind HTTPS on a spare
  domain; keep it up until the app is approved. Steps for them: open the app,
  enter the URL, paste the token, tap Connect.
- **Ads**: No, the app contains no ads.
- **Content rating**: start the questionnaire, category "All other app types".
  Answer No to every question (no violence, sexuality, profanity, controlled
  substances, gambling, user-to-user communication, location sharing or digital
  purchases). The expected rating is Everyone / PEGI 3.
- **Target audience**: 18 and over only. Not designed for children.
- **News app**: No. **Government app**: No. **Health**: none of the health
  features.
- **Financial features**: the app offers personal finance management
  (budgeting, expense tracking). It does not offer loans, payments, banking,
  crypto, trading or insurance, and it moves no money.
- **Data safety**: FireRaccoon sends nothing to its developer. Google counts
  data sent to any server, including one the user runs, as collected, so the
  honest answers are:
  - Does your app collect or share any of the required user data types? **Yes.**
  - Is all collected data encrypted in transit? **Yes** (release builds allow
    HTTPS only).
  - Account creation: **My app does not allow users to create an account.**
  - Data types: **Financial info, Other financial info** (and **Purchase
    history** if you want to be thorough). For each: Collected yes, Shared no,
    Processed ephemerally no, Required (users cannot turn it off), Purpose
    **App functionality**.
  - Users can request deletion: they delete it on their own Firefly III server.
- **Advertising ID**: No, the app does not use it.

### 5. Internal testing (optional, minutes)

Testing, Internal testing, Create new release. Upload the AAB from step 1 (or
from the GitHub release of the latest tag once step 2 is in place), paste the
release notes from `stores/text/play/release_notes.txt`, roll out, and add your own
account as a tester. Google Play only accepts a build uploaded by hand as the
very first one; every later build can come from CI.

### 6. Closed testing (required before production)

New personal developer accounts must run a closed test with **at least 12
testers who stay opted in for at least 14 days** before they may apply for
production.

1. Testing, Closed testing, the default track ("Alpha"), Testers: create an
   email list or link a Google Group with 12 or more people.
2. Create a release on that track with the same AAB, review it, start the
   rollout. It goes to review, usually within days.
3. Share the opt-in link with the testers. Each one must open it, accept, and
   install the app from Play. Count from the day the twelfth opts in.
4. Ask them to use it and send feedback during the 14 days; Google asks about
   it when you apply.

### 7. Production

After 14 days with 12 testers, Dashboard, "Apply for production". Answer the
questions about the test, then create a production release from the same build
(Testing, Closed testing, Promote release, Production) and roll out, staged at
20% first if you like.

### 8. Automate uploads

1. Google Cloud Console: create a project (or reuse one), enable **Google Play
   Android Developer API**.
2. IAM, Service accounts: create one named `fireraccoon-play`, then Keys, Add
   key, JSON. Keep the file.
3. Play Console, Users and permissions, Invite new users: the service account's
   email, app access to FireRaccoon, permissions "Release to testing tracks",
   "Release apps to production" if CI should ever publish there, and "Manage
   store presence".
4. GitHub secret `PLAY_SERVICE_ACCOUNT_JSON`: the whole JSON file.
5. Optional repository variables: `PLAY_TRACK` (`internal` by default; `alpha`
   is the closed test, then `production`) and `PLAY_RELEASE_STATUS` (`draft`
   by default, which leaves the rollout to you; `completed` once the app has
   passed its first review).

From then on, tagging a release on `main` uploads the signed bundle with its
release notes and the listing to `PLAY_TRACK`, and listing changes on `main`
go up on their own.

## Each release

1. Bump `version:` in `pubspec.yaml`: the name and the build number, for
   example `0.23.0+3`. Google Play needs a higher build number every time.
2. Rewrite `stores/text/play/release_notes.txt` with this release's notes in
   every language.
3. Regenerate the screenshots if screens changed.
4. Merge to `main` and tag as usual. CI does the upload.
