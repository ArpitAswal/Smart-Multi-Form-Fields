# Implementation status

This file tracks implementation status. See [CHANGELOG.md](CHANGELOG.md) for
versioned changes and [README.md](README.md) for usage.

| Configuration | Status | Release |
| --- | --- | --- |
| `SmartTextConfig` | Implemented | 1.0.0 |
| `SmartPasswordConfig` | Implemented | 1.1.0 |
| `SmartPhoneConfig` | Implemented | 1.2.0 |
| `SmartOtpConfig` | Implemented | 1.3.0, improved in 1.4.0 |
| `SmartDateConfig` | Implemented | 1.4.0 |
| `SmartSelectConfig<T>` | Implemented, with a demo and widget tests | 1.5.0 |

The Select demo covers local, remote, and combined search, recent selections,
validation, external focus and styles, and controlled selection. The host owns
remote data access and recent-item persistence. The example and widget tests
are useful verification surfaces; native keyboard and accessibility behavior
also depends on the target platform.
Regression coverage includes closing or selecting during an async request,
controller updates with the same ID, and clearing an open suggestion list.
