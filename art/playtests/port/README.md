# Wreck Bay comparison · 26 December 2026

The new port view replaces the block-built boats with curved hulls, an open breach, mast stays and a torn sail. The lamp now clears the western bow. The **new combined pilot cost about 50 MiB more peak resident memory** than the first coastal pilot. Both port samples were slower on this shared software renderer. The timing spread is too wide to isolate the wreck cost or infer performance on a phone or gaming PC.

## Matched gameplay views

| View | Original campaign | Coast and first Lark | Coast, wrecks and Lark LOD |
| --- | --- | --- | --- |
| Port at 16:15 | [Base](base1-port.png) | [Old](old1-port.png) | [New](new1-port.png) |
| Shore at 09:15 | [Base](base1-shore.png) | [Old](old1-shore.png) | [New](new1-shore.png) |
| Portrait at 09:15 | [Base](base1-portrait.png) | [Old](old1-portrait.png) | [New](new1-portrait.png) |

The port camera position matches exactly across builds. On the shore and portrait views the redesigned terrain lowers the camera by 8.9 cm relative to the original. The pilot cameras match each other in every view. The new inlet adds distinct cliff faces, tidal water and shoreline rocks. The old and new pilot portraits are pixel-identical at the sampled zoom. These single frames do not establish animation quality or rule out visible LOD transitions.

## Benchmarks

Each time pair is **median / p95 in milliseconds**, across 20 frames per shot. RSS is the full process peak in MiB. Follow a run name to the 60 raw observations. The six processes ran in the order below.

| Run | Shore ms | Port ms | Portrait ms | Peak RSS MiB |
| --- | ---: | ---: | ---: | ---: |
| [base1](base1.txt) | 168.5 / 238.8 | 107.3 / 138.1 | 295.5 / 544.7 | 969.9 |
| [old1](old1.txt) | 292.3 / 401.2 | 334.2 / 643.6 | 243.7 / 567.8 | 1,146.1 |
| [new1](new1.txt) | 189.8 / 337.7 | 432.5 / 683.6 | 317.9 / 598.8 | 1,195.5 |
| [new2](new2.txt) | 411.7 / 821.4 | 523.0 / 1135.4 | 576.0 / 825.2 | 1,196.3 |
| [old2](old2.txt) | 259.5 / 741.4 | 168.5 / 253.8 | 247.2 / 458.4 | 1,145.9 |
| [base2](base2.txt) | 314.5 / 747.9 | 259.2 / 604.9 | 160.1 / 280.5 | 970.8 |

The port view rose from 49,291 primitives and 120 draw calls in the original campaign to 144,389 and 141 in the first coastal pilot. The revised pilot added 3,549 primitives with draw calls unchanged at 141. Peak RSS was about 226 MiB above the original game. Every second-round PNG matched its first-round counterpart byte for byte, so only one copy per build and camera is stored.

The realm campaign test, asset imports and other optimization tests competed for CPU throughout this exercise. The order reversed for round two, but load varied. Even the baseline port median moved from 107.3 to 259.2 ms. The revised pilot's high p95 therefore warrants an isolated hardware repeat before a decision about default enablement. Test the Lark and wreck changes separately to attribute costs.

[Build commits, measurement method and replay instructions](METHOD.md) · [Scene harness](port_profile.gd) · [All measurements](measurements.txt)
