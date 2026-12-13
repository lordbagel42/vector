# wire-os-victor: the robot software

`wire-os/anki/victor` is WireOS's fork of Anki's `victor` repository. It builds everything installed to `/anki` on the robot. Build and deploy steps are in [building.md](building.md#victor-build-robot-software-only). Paths below are relative to `wire-os/anki/victor`.

The original Anki design docs are still useful: `docs/architecture/` (overview, behaviors, intents, BEI conditions, animations, vision, faces, emotions, neural nets) and `docs/development/` (CLAD, debugging, logging, web server, switchboard BLE protocol). Their Confluence links are dead. The README states the maintainer's PR policy: library upgrades, behaviors Anki had planned, docs, and optimizations are welcome; "GPT box" integrations and making Vector behave like Cozmo are not.

## Layout

| Directory | Contents |
|---|---|
| `robot/` | `vic-robot`: `supervisor/src` (control loop), `hal/src` (hardware access), `hal/spine` (body board UART protocol); body and cube firmware |
| `animProcess/` | `vic-anim` (`src/cozmoAnim`) and `vic-bootAnim` (`src/bootAnim`) |
| `cannedAnimLib/` | Animation loading, procedural face rendering |
| `engine/` | `vic-engine`: AI, behaviors, actions, vision, world model. `main` is in `engine/tools` |
| `cloud/` | Go module `github.com/digital-dream-labs/vector-cloud`: `vic-cloud` and the SDK gateway |
| `platform/` | `switchboard` (BLE setup), `update-engine`, camera, gpio, fault code display, logging tools, `config/` (templates for `/anki/etc`) |
| `coretech/` | Shared C++: common, messaging (IPC), vision, neural nets, planning |
| `clad/`, `robot/clad/`, `victor-clad/` | CLAD message definitions and the CLAD compiler |
| `lib/` | `util` (Anki utility library), audio, mic data, DAS analytics client |
| `webServerProcess/` | civetweb web server library linked into engine and anim |
| `resources/` | Config JSON, behavior definitions, models, web pages, sprites |
| `3rd/` | Prebuilt third-party libraries: OpenCV, TFLite, protobuf, Picovoice, Wwise, Opus, Alexa SDK, flatbuffers, sjpeg |
| `tools/` | Build tooling, protobuf definitions, behavior code generators, SDK |
| `simulator/`, `test/` | Webots simulator and unit tests |
| `EXTERNALS/` | Submodule with audio and animation assets |

## Processes

`anki-robot.target` starts the processes in this order. The systemd units are not in this repository; they are in `wire-os/poky/victor/meta-anki/recipes/anki-robot/files/`, and each reads `/anki/etc/vic-*.env` and runs `/anki/bin/vic-*`.

| Binary | Source | Tick | Job |
|---|---|---|---|
| `vic-robot` | `robot/` | 5 ms | Motor control for wheels, head, and lift; localization, path following, docking, cliff and pickup detection, backpack lights. Talks to the body board over `/dev/ttyHS0` (`robot/hal/spine/spine.c`) |
| `vic-anim` | `animProcess/src/cozmoAnim/` | 33 ms | Plays animations, draws the face, Wwise audio, microphone processing, Picovoice wake word (`speechRecognizer/`), TTS, Alexa, CCIS screens. Relays all engine ↔ robot messages so they stay in order |
| `vic-engine` | `engine/` | 60 ms | Behaviors, actions, vision, BlockWorld and FaceWorld, navigation map, mood, cubes, SDK interface, web server on port 8888 |
| `vic-cloud` | `cloud/cloud/`, `cloud/internal/` | | Voice streaming, jdocs (settings documents), tokens, log upload. It also runs the gateway (`go mainGateway()`): gRPC plus REST over HTTPS on port 443 for the SDK and phone app |
| `vic-switchboard` | `platform/switchboard/switchboardd/` | | Bluetooth LE pairing and Wi-Fi setup |
| `update-engine` | `platform/update-engine/` | | OTA download and install |
| `vic-dasmgr` | `dasmgr/` | | Analytics |

The CMake target for a separate `vic-gateway` is commented out; the gateway now runs inside `vic-cloud`. The prebuilt `bin/vic-gateway` and `bin/vic-cloud` binaries in the tree appear unused. The standalone `vic-webserver` target is also commented out; the web server library is linked into `vic-engine` (port 8888) and `vic-anim` (port 8889). The port 8080 server is `wired`, a separate repository ([services.md](services.md)).

## Messaging

Processes talk over Unix domain sockets in `/dev/socket/` (in `/tmp/` under the simulator). The names are in `coretech/messaging/shared/socketConstants.h`, for example `_anim_robot_server_`, `_engine_anim_server_`, `_engine_gateway_proto_server_`, `_switchboard_gateway_server_`, `mic_sock`, `jdocs_server`, and `token_server`. The Go side is in `cloud/internal/ipc/` and `cloud/cloud/ipc_manager.go`.

There are two message formats:

- **CLAD** is Anki's own binary message format, used between the C++ processes and in some Go IPC. Definitions are `.clad` files in `clad/src/clad/` (engine, gateway, cloud, types, behavior types) and `robot/clad/src/clad/` (engine ↔ anim ↔ robot). The compiler is `victor-clad/tools/message-buffers/`; it generates C++, Go, and Python into `generated/clad*` at build time. Never edit generated files. `docs/development/clad.md` explains the syntax.
- **Protobuf** defines the SDK and app API (the gateway). Definitions are in `tools/protobuf/gateway/public/*.proto` (`external_interface.proto`, `messages.proto`, `behavior.proto`, `settings.proto`, and others). Go output goes to `cloud/internal/proto/external_interface/` through `cloud/protoc-wrapper.sh`; C++ output goes to `generated/proto/` and is compiled into the engine.

## Behaviors

A behavior is a C++ class plus one or more JSON instances. The engine keeps a stack of active behaviors; only the top one is in control. A behavior names the behaviors it can delegate to with `GetAllDelegates()`, says when it can start with `WantsToBeActivated()`, and runs in `BehaviorUpdate()`. At least one behavior (`Wait` if nothing else) is always active.

- Classes: `engine/aiComponent/behaviorComponent/behaviors/<category>/behaviorX.{h,cpp}`, deriving from `ICozmoBehavior` (`behaviors/iCozmoBehavior.h`). Categories include `animationWrappers`, `coordinators`, `dispatch`, `reactions`, `freeplay`, `sleeping`, `observing`, `sdkBehaviors`, `weather`, and `timer`.
- Stack and manager: `behaviorSystemManager`, `behaviorStack`, `behaviorContainer` in `engine/aiComponent/behaviorComponent/`.
- Conditions used in JSON (BEI conditions): `engine/aiComponent/beiConditions/`, with types in `clad/src/clad/types/behaviorComponent/beiConditionTypes.clad`.
- JSON instances: `resources/config/engine/behaviorComponent/behaviors/` (about 350 files; the main tree is under `victorBehaviorTree/`). Each sets `behaviorClass` and `behaviorID`, and production behaviors must set `associatedActiveFeature` (a unit test checks this).
- Root: `resources/config/engine/behaviorComponent/victor_behavior_config.json` (normal base `InitNormalOperation`, then `ModeSelector`; onboarding `Onboarding`; dev `DevBaseBehavior`).
- Voice and app intents map to behaviors in `user_intent_map.json` in the same directory.

To add a behavior:

1. Run `tools/ai/createNewBehavior.py`, which creates `behaviorFoo.{h,cpp}`.
2. Run `tools/ai/generateBehaviorCode.py`. It regenerates `behaviorClasses.clad`, `behaviorIDs.clad`, and `behaviorFactory.cpp` from the class and JSON directories. Do not edit those three files by hand.
3. Add a JSON instance and list its ID as a delegate of a parent, such as a coordinator or dispatcher in `victorBehaviorTree/`.

`docs/architecture/behaviors.md` has the full guide. `tools/ai/plotBehaviorTree.sh` draws the tree.

Actions (drive, turn, play animation) are in `engine/actions/`. Animation triggers are in `clad/src/clad/types/animationTrigger.clad`. Most canned animations and all Wwise sound banks come from `EXTERNALS`; a few local animations are in `resources/config/engine/animations/`, and sprites are in `resources/config/sprites/`.

## Resources and models

`resources/config` is installed to `/anki/data/assets/cozmo_resources/` on the robot.

- Engine config: `resources/config/engine/*.json` (vision, mood, TTS, settings, jdocs, lights), plus `features.json` and `experiments.json`.
- Face detection and recognition: YuNet and MobileFaceNet TFLite models in `resources/config/engine/vision/dnn_models/`, code in `coretech/vision/engine/faceTrackerImpl_yunet.cpp` and `faceRecognizer_yunet.cpp`.
- Wake word: Picovoice Porcupine 1.5 (`3rd/picovoice`, `animProcess/src/cozmoAnim/speechRecognizer/speechRecognizerPicovoice.cpp`), models `resources/speech-recognition/picovoice/{hey_vector,hey_cosmo,alexa}.ppn`. A custom wake word made through `wired` is stored on the robot at `/data/data/com.anki.victor/persistent/picovoice/custom_1-5-0.ppn`.
- Web pages for ports 8888 and 8889: `resources/webserver/` (`webViz.html`, `consolevarsui.html`, and others); see `docs/development/web-server.md`.
- `/anki/etc/*.env` and other config come from `platform/config/<flavor>/` (development, shipping, oskr, and others).

## Code conventions

There is no `.clang-format` or lint config. Follow the existing Anki style: 2-space indent, `_memberName` fields, `PascalCase` methods, and log calls like `LOG_INFO("ClassName.Method.Event", "fmt", ...)`. The toolchain builds with `-Werror`, so a warning fails the build.

Unit tests in `test/` and `coretech/` are only built for the macOS platform (`-p mac`), and nobody has confirmed that path still works under WireOS. In practice, verify a change by building for the robot and checking behavior on a real robot or in the simulator.

## Pinned version

The pinned commit is from 2026-10-30. Upstream `main` has moved on; at the time of writing it includes a change that runs Vector at 60 fps. Check the upstream log before assuming a feature is missing.
