# Faces in conversation

[Original and revised models](residents.jpg) • Sela, Tavi and Bram at an inspection camera. The top row uses the older assets. The bottom row uses five shared body studies across the market population. See [ordinary gameplay and Blender sources](../../folk/README.md).

| Conversation | Desktop | Simulated touch |
|---|---|---|
| The toad errand | [Sela](desktop-Sela.png) | [Sela](touch-Sela.png) |
| The bakery | [Tavi](desktop-Tavi.png) | [Tavi](touch-Tavi.png) |

These combined frames show the new traveler, residents and dialogue placement. They precede the wall finishing pass. Short conversations move down to keep faces in view. The test checks that the speaker’s eyes clear the panel and touch choices have separate space.

```sh
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" godot --path game --audio-driver Dummy --resolution 1280x720 --fixed-fps 30 --script "$PWD/tests/conversation.gd"
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" godot --path game --audio-driver Dummy --resolution 960x540 --fixed-fps 30 --script "$PWD/tests/conversation.gd" -- --touch
```
