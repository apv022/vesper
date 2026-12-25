# Motion studies for Vesper

[Watch the original gallery motion](renders/Court.mp4) · [Rig and test notes](README.md)

These links are study material. No footage, meshes, animation curves or audio were extracted. The right column separates what the gallery does today from proposed campaign work.

| Study | What to look for and how to apply it |
| --- | --- |
| [Blender Studio, Weight Shift](https://studio.blender.org/training/animation-fundamentals/5d69b398c4769bb8cceb0709/) | Pablo's Sky exercise uses overlapping action and clear staging. In the gallery the pelvis lowers into guard, elbows fold and the head compensates for torso pitch. Next pass should put more weight over the supporting leg before lifting the other foot. |
| [GDC, Fluid and Powerful Animation within Frame Restrictions](https://www.gdcvault.com/play/1020575/Animation-Bootcamp-Fluid-and-Powerful) | Study how a few strong keys communicate anticipation under tight input timing. At the Traveler's 640 ms attack duration the current wind-up gets about 166 ms. Check the sword silhouette at that point with the camera behind the shoulder. |
| [Santa Monica Studio, Combat and Enemies Elevated](https://www.youtube.com/watch?v=_pOv4ovN-dM) · [Sucker Punch, State of Play](https://www.youtube.com/watch?v=1fMlkQy7r28) | Compare broad weapon arcs with the stillness of a waiting sword stance. Look at how far a shoulder travels beyond contact before the weapon returns. Vesper's strike lands at 43%, carries through past 49% and unwinds by the final key. For a future enemy telegraph, hold the wind-up longer while keeping the actual swing fast. |
| [Naughty Dog, Motion Matching in The Last of Us Part II](https://www.naughtydog.com/blog/naughty_dog_at_gdc_2021) · [Uncharted 4 workflow and prototyping](https://www.gdcvault.com/play/1024309) | Treat transitions as testable gameplay. Check the planted ankle across a speed change and inspect the next contact. This small library uses phase-matched Walk → Run and a baked two-link solve. It has no motion database. |
| [Godot AnimationTree](https://docs.godotengine.org/en/4.8/tutorials/animation/animation_tree.html) · [turn-in-place demonstration](https://dev.epicgames.com/community/learning/tutorials/nOJx/unreal-engine-implementing-character-turn-in-place-animation?lang=en-US) | Future lock-on locomotion needs matched left, right and backward cycles at the same contact phases. Blend by local planar velocity in BlendSpace2D. At near-zero speed, choose a pivot foot, sample a turn by yaw and replant before switching feet. Gallery A/D rotates the display, with no planted turn clip. |

## Reusable asset checks

- [Godot TPS demo](https://github.com/godotengine/tps-demo) lists [CC BY 3.0 assets and MIT code](https://github.com/godotengine/tps-demo/blob/master/LICENSE.md). Its shooter pose and weapon grip would require a different upper-body treatment.
- [Rain rig v3](https://studio.blender.org/characters/rain/v3/) has Blender Studio's CC BY credit requirements on the download page. [Sprite rig and loops](https://studio.blender.org/characters/sprite/v1/) are also marked CC BY, with an older Blender compatibility warning. These are useful examples of artist controls and loop organization. Neither matches the 18-bone plate harness, sword socket and cape. No external rig, driver script or animation was incorporated.
