# Smart Multi Form Fields architecture

This document describes the package boundary, source layout, component
relationships, runtime flow, and decisions shared by all field types. For public
configuration and examples, see [README.md](README.md). For the example app's
user journeys, see [app_flow.md](app_flow.md).

## System context

`smart_multi_form_fields` is a Flutter package embedded in a host application.
The host supplies configuration, Flutter theme and locale, optional controllers,
and any external services. The package renders fields and exposes their state.
The example app is a separate consumer inside this repository. There is no
package-managed server, database, navigation stack, or persistence layer.

```mermaid
flowchart LR
  App[Host Flutter app] --> API[Public package API]
  App --> Services[App-owned services and storage]
  API --> Dispatch[SmartFormField dispatcher]
  Dispatch --> Fields[Concrete field widgets]
  Fields --> Shell[Shared shell]
  Fields --> Flutter[Flutter Material and platform input]
```

## Core philosophy

The host creates one `SmartFormField` widget with a concrete configuration.
The public widget routes that configuration to a concrete renderer. Shared
layout and state management live in a base shell. This keeps common behavior
consistent while preserving type-specific configuration and implementation.

## Technology and package boundary

The package uses Dart 3 sealed classes and pattern matching with Flutter's
Material widget and state lifecycle. `pubspec.yaml` declares Dart `^3.10.0`,
Flutter, `intl_phone_field_v2`, and `phone_numbers_parser`. The example owns
its application scaffold and navigation. The package manifest currently
declares Android and iOS platform support. Package consumers integrate it as a
dependency, and platform text input, keyboard and accessibility behavior is
provided through Flutter and the host platform.

The package does not prescribe a host state-management library, dependency
injection container, networking client, or storage engine. Flutter widget state
and supplied callbacks or controllers form the integration boundary.

## Sealed config hierarchy

`SmartFieldConfig` is the sealed base in
`lib/src/config/smart_field_config.dart`. The six concrete configurations are
`part` files in the same Dart library. Sealing allows the dispatcher switch to
be exhaustive. Each concrete class holds its own options and inherits the
shared configuration surface. `SmartSelectConfig<T>` also carries a generic
item type through its callbacks and renderer factory.

The public barrel file exports the config library as one unit. Individual
`part` files are not exported separately. The package also exports the widget,
supporting types, helpers, and `SmartBaseShellState` for keyed access.

## Widget routing architecture

`SmartFormField` is a stateless dispatcher in
`lib/src/widgets/smart_form_field.dart`. Its exhaustive switch creates the
matching widget under `widgets/fields/` and forwards the caller's key. The
generic select config constructs its own typed renderer through `buildField`,
so the item type survives dispatch. Field implementations stay internal.

```mermaid
flowchart TD
  C[Concrete SmartFieldConfig] --> D[SmartFormField switch]
  D --> I[Matching field implementation]
  I --> B[SmartBaseShellState]
  B --> V[Validation and public state]
  B --> U[Label, field, helper or error]
```

## Template method pattern

`SmartBaseShell` and `SmartBaseShellState` in `widgets/base/` own the shared
field frame, label, supporting text, error state, focus node, and text
controller lifecycle. Each concrete field supplies its input with
`buildFieldWidget` and overrides hooks when it has a different value or
validation rule. The shell provides `validate()`, `reset()`, `value`, and
`setError()` to callers holding a `GlobalKey<SmartBaseShellState>`.

## Folder structure

```text
lib/
  smart_multi_form_fields.dart          Public exports
  src/
    config/
      smart_field_config.dart           Sealed base and Dart library
      smart_*_config.dart               Six concrete config parts
    core/
      constants/                        Shared constants
      enums/                            Field and strength enums
      extensions/                       String helpers
      utils/                            Validation and strength scoring
    formatters/                         Input formatters
    widgets/
      smart_form_field.dart             Public dispatcher
      base/                             Shared shell and strength meter
      fields/                           Six renderers and date picker helper
example/lib/
  main.dart                             Combined registration example
  screens/                              Demo navigation and field screens
test/                                   Logic and widget tests
```

The dispatcher depends on the config library and concrete renderers. Renderers
depend on the shared shell and only the utilities they need. The example
imports the public package API. Tests exercise that API and its rendered
behavior. Source files under `src/` are implementation details unless the
barrel explicitly exports them.

### Code navigation

| Start here | Responsibility and next file to inspect |
| --- | --- |
| `lib/smart_multi_form_fields.dart` | Public exports. Check this before changing a consumer-facing API. |
| `lib/src/config/smart_field_config.dart` | Shared configuration and `part` declarations. Concrete config files are in the same library. |
| `lib/src/widgets/smart_form_field.dart` | Exhaustive routing and forwarding of the key to the field implementation. |
| `lib/src/widgets/base/smart_base_shell.dart` | Shared layout, ownership, validation hooks, and keyed state methods. |
| `lib/src/widgets/fields/` | Concrete widget state, input behavior, and integrations. Each renderer extends the shell. |
| `lib/src/core/` and `lib/src/formatters/` | Shared helpers, enums, scoring, constants, and input transformations. |
| `example/lib/main.dart` and `example/lib/screens/` | Public API integration and dedicated interactive demonstrations. |
| `test/` | Regression coverage for public field behavior and shared logic. |

One intentional coupling needs care: `smart_field_config.dart` imports the
generic select renderer, while the renderer uses the config library. The
config's factory preserves `T` through the non-generic dispatcher. When
changing this boundary, verify typed callbacks and controller behavior as well
as exhaustiveness. Other consumers should use the barrel, rather than rely on
internal paths.

## Validation flow

1. A field supplies its current value to the shell when validation is
   requested or its configured validation mode triggers.
2. The shell applies shared normalization and built-in checks.
3. Where implemented, the concrete renderer's `validateFieldValue` hook checks
   its own value.
4. Shared configured validators run in order and stop on the first error.
5. The shell stores the result and renders either the error or helper text.

Some concrete renderers override `validate()` and add checks after calling the
shared implementation. Do not assume every field uses an identical order.
Read the relevant renderer before changing validation ordering or return values.

`setError()` lets the host display a service response through the same error
frame. The host decides when to submit values and how to interpret service
responses. Field state remains in Flutter widget state and controllers.

## Theme integration

The shell reads `Theme.of(context)` and uses Material theme values. Configured
field styles override the corresponding text presentation. Concrete renderers
use theme colors and input decoration where appropriate. The host controls
the app theme and locale. The package has no separate global theme registry.

## Controller ownership and lifecycle

The shell creates a text controller and focus node when the host does not
provide them. It disposes only objects it created. A host-supplied controller
or focus node remains the host's responsibility. A renderer that supports
changing bindings on widget update opts into the shell's rebinding path.
Select fields also have a typed selection controller owned by the caller.

Only renderers opting into `updatesFieldBindings` use the shell's controller
and focus-node rebinding on `didUpdateWidget`. Other renderers may manage
specific listeners separately. When changing bindings, remove old listeners,
respect ownership, attach new listeners, and verify updates and disposal in a
widget test. The shared shell retains its state with
`AutomaticKeepAliveClientMixin` when used in compatible parent layouts.

Transient state such as validation errors, loading, and open menus belongs to
the relevant field state. Stateful renderers cancel or ignore asynchronous
work when a newer request supersedes it or the widget is disposed.

## Debounced and asynchronous work

The package coordinates input delays and request generations where fields
support asynchronous work. A generation check prevents an earlier response
from replacing later field state. In `SmartTextConfig.search`, the package
passes an `isCurrent` callback so the host can protect its own result state.
The package does not own network transport or persisted result caches.

The `Future` itself is not necessarily cancelled when its result becomes
obsolete. The relevant renderer checks its request generation and mounted state
before applying a response. Callers must independently guard updates to their
own state when an API exposes that responsibility to them.
Closing a selection menu or committing an option invalidates its pending
request. Clearing an open selection editor refreshes its empty-query choices.

## Extensibility strategy

To add a field type, create a concrete config `part` in `config/` and register
it in `smart_field_config.dart`. Add its type enum member and a renderer under
`widgets/fields/`. Extend `SmartBaseShell`, implement the field widget and any
value or validation hooks, then add a case to the dispatcher. Extend the
example, tests, and public documentation. The exhaustive switch exposes a
missing route during compilation.

### Change impact and integrity rules

| Change | Connections to check |
| --- | --- |
| Shared config or shell | All concrete configs and renderers, ownership, validation order, and existing consumers. |
| Public export or signature | Barrel exports, generic types, source compatibility, examples, and release notes. |
| New config or renderer | Dart `part`, enum, dispatcher switch, shell hooks, demo routing, tests, and docs. |
| Value, validation, or reset | Keyed state access, callbacks, externally owned controllers, error display, and form integration. |
| Async work or popup layout | Stale responses, disposal, focus changes, keyboard insets, scrolling, and error states. |
| Theme or supporting text | Material theme fallback, explicit overrides, disabled/error states, and narrow or enlarged text layouts. |

Keep one source of truth for each state value. Keep caller-owned objects alive
and make cleanup explicit for package-owned listeners and objects. Preserve the
typed value through routing and avoid converting it to display text as its
identity. Preserve the exhaustive switch and the existing shell contract when
adding behavior. These are architectural constraints to verify in code review
and tests, rather than claims that all existing implementation paths are
identical.

## Design patterns used

| Pattern | Role in this package |
| --- | --- |
| Sealed hierarchy | Bounds the set of field configurations and enables exhaustive routing. |
| Dispatcher | Routes one public widget to a concrete renderer. |
| Template method | Keeps shared field framing and state hooks in the base shell. |
| Ordered validation | Runs shared, field, and caller checks with the first error shown. |
| Generation token | Keeps stale asynchronous work from updating current field state. |

## SOLID principles

Config classes describe inputs, the dispatcher handles routing, the shell
handles shared field behavior, and concrete renderers handle their own input.
These responsibilities limit the files touched by most changes. The sealed
hierarchy deliberately requires editing the central library and switch when a
new type is added. This favors compiler-checked completeness over runtime
registration. Shared shell hooks keep concrete renderers dependent on a small
common contract.

## Error handling

Validation errors are returned as strings and displayed by the shell.
Asynchronous field work catches failures within its renderer and presents a
recoverable state where supported. Host service errors can be injected through
`setError()`. The package does not silently treat failed remote work as a valid
selection. Disabled fields keep their value readable and avoid user input.

## Performance considerations

Controllers are created with field state and disposed with it when owned by
the package. Debouncing reduces repeated asynchronous calls. Generation checks
discard stale responses. Menus render their rows through lazy lists and cap
their height while following the field width. These choices keep the package
usable in scrollable forms and under keyboard resizing.

## Testing strategy

Widget tests cover public routing, validation, controllers, focus and keyboard
layout, and asynchronous ordering. Logic tests cover shared helpers and
scoring. `flutter analyze` checks type and lint errors. The example app
exercises all six config types and acts as a manual integration surface.

For a change to shared shell code, exercise affected existing renderers as well
as the new path. For a field-specific change, test observable behavior through
the public import, including ownership and failure paths where relevant. Widget
tests simulate layout and input; they cannot establish native keyboard,
platform autofill, or screen-reader behavior on every device. Use the example
app on a target device when a change depends on those platform interactions.

## Repository documentation

| Document | Purpose |
| --- | --- |
| [README.md](README.md) | Package installation, public API usage, examples, and property reference. |
| [app_flow.md](app_flow.md) | User journeys through the example app. |
| [PACKAGE_SUMMARY.md](PACKAGE_SUMMARY.md) | Package overview and capabilities. |
| [PROGRESS.md](PROGRESS.md) | Current implementation status. |
| [sealed_config.md](sealed_config.md) | Quick map of the sealed configuration types. |
| [CHANGELOG.md](CHANGELOG.md) | Versioned changes and limitations. |
| [agent.md](agent.md) | Repository working conventions. |

## Security considerations

The package does not store credentials, codes, or selected values outside
Flutter field state and supplied controllers. Obscuring and platform autofill
use Flutter input facilities. The host is responsible for authentication,
authorization, service validation, persistence, and transport security.
