# kanti_tts for Nim

**A small English voice that speaks offline, 254 KB.** Text to speech (TTS) for Nim programs with the engine and the voice compiled in. No server, no API key and no download while it runs.

[![Type a sentence and hear it made in your browser](https://raw.githubusercontent.com/kantiai/kanti-tts/main/assets/card.png)](https://kantiai.com/?utm_source=nimble&utm_medium=listing)

[Hear it at kantiai.com](https://kantiai.com/?utm_source=nimble&utm_medium=listing) · [All toolkits](https://github.com/kantiai/kanti-sdk) · [A voice of your own](https://kantiai.com/for-products/)

## Install

```sh
nimble install kanti_tts
```

It needs Nim 2.0 or later and a C compiler.

## Example

```nim
import kanti_tts

wavToFile("Your coffee is ready.", "kanti.wav")
```

## Build from source and test

```sh
git clone https://github.com/kantiai/kanti-tts-nim
cd kanti-tts-nim
nimble test
```

## Licence

Apache-2.0. Keep `LICENSE`, `NOTICE`, and `CMUDICT-LICENSE` with every distribution.
