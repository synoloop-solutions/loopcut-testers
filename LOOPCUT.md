# Testing LoopCut with these agents

This copy of [mobile-agent-testers](https://github.com/pierridotite/mobile-agent-testers)
tests [synoloop-solutions/loopcut](https://github.com/synoloop-solutions/loopcut).
What was added for LoopCut:

- `briefs/loopcut.md`: what the testers do (a captioned video from a sample clip, the
  silent clip's "no sound" message, the Storage page, Privacy, brand kits, Auto-Edit setup
  up to sign-in). They never sign in.
- `media/talk.wav` + `scripts/make_media.sh` + the `media` job: three sample clips
  (talking, silent, B-roll) built once per run and put in every phone's gallery
  (`scripts/android/run_agent.sh`, the iOS "Sample clips into Photos" step).

## Secrets (once)
- `setup.ps1` (Windows) sets `ARTIFACT_PASSPHRASE` and your Claude token, and writes the
  key that decrypts the reports to `~/.mobile-agent-testers/`.
- `SOURCE_REPO_TOKEN`: a read-only token for the private loopcut repo
  (fine-grained, "Contents: Read" on synoloop-solutions/loopcut):
  `gh secret set SOURCE_REPO_TOKEN`

## Run
LoopCut has no Gradle wrapper, so both builds download Gradle 8.11.1, as Codemagic does.

```bash
G='curl -sSL -o /tmp/g.zip https://services.gradle.org/distributions/gradle-8.11.1-bin.zip && unzip -q -o /tmp/g.zip -d /tmp/gradle && GR=/tmp/gradle/gradle-8.11.1/bin/gradle'
gh workflow run agent-testers.yml \
  -f source_repo=synoloop-solutions/loopcut -f ref=main -f app_id=com.loopcut.app \
  -f brief=briefs/loopcut.md \
  -f android_personas=anna,malik,grace -f ios_personas=noah,clara,yuki \
  -f android_build="$G && \$GR :app:assembleDebug --no-daemon -Dorg.gradle.jvmargs=-Xmx3g" \
  -f apk_path=app/build/outputs/apk/debug/app-debug.apk \
  -f ios_build="$G && brew install -q xcodegen && \$GR :shared:linkDebugFrameworkIosSimulatorArm64 --no-daemon -Dorg.gradle.jvmargs=-Xmx3g && cd iosApp && xcodegen generate && xcodebuild -project LoopCut.xcodeproj -scheme LoopCut -configuration Debug -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' -derivedDataPath build ARCHS=arm64 ONLY_ACTIVE_ARCH=NO CODE_SIGNING_ALLOWED=NO build" \
  -f ios_app_path=iosApp/build/Build/Products/Debug-iphonesimulator/LoopCut.app
gh run watch
bash scripts/collect.sh <run id>   # decrypts the reports into runs/<id>/SUMMARY.md
```
