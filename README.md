# HeyClicky for Fedora KDE

HeyClicky answers spoken questions about your screen and points at relevant controls. Hold the shortcut, ask a question, and release it to send.

This fork targets **Fedora 44 x86_64 with KDE Plasma 6.8 on Wayland**. The local test machine uses Plasma 6.8.2, PipeWire, and a single display at 200% scale. Other distributions, desktop environments, X11 sessions, and monitor layouts are outside this setup's verification scope.

## Install and run

1. Install the Fedora packages listed in the [setup guide](docs/FEDORA-KDE.md#install).
2. Run `./install.sh` from the checkout.
3. Open **HeyClicky (Fedora)** in Plasma.
4. Select a speech and vision provider in **Settings → Models**.
5. Hold the shortcut shown in the panel. New installs suggest `Ctrl+Alt+Shift+Space`.

The panel and tray can also start and stop listening. Run `heyclicky --doctor` to check dependencies and provider access. The [setup guide](docs/FEDORA-KDE.md) covers capture, shortcuts, credentials, testing, and removal.

The setup guide uses local Whisper for transcription, OpenRouter for screen questions, and Speech Dispatcher for replies. OpenRouter receives your transcript and screenshot. Close private windows before sharing your screen with a cloud provider.

## Source

This community fork builds on [mahendraDew/heyclicky-linux](https://github.com/mahendraDew/heyclicky-linux) and [Farza's public Clicky project](https://github.com/farzaa/clicky). The repository uses the MIT license. The [upstream README](https://github.com/mahendraDew/heyclicky-linux/blob/eaa3f477d1d8f6863972a768d188d6266cda250d/README.md) documents the original provider and CLI options.
