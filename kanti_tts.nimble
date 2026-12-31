version       = "1.0.1"
author        = "Kanti AI"
description   = "A small English voice that speaks offline: text to speech (TTS) in 254 KB, voice included"
license       = "Apache-2.0"
srcDir        = "src"

requires "nim >= 2.0.0"

task test, "Speak 50 sentences and compare every sample":
  exec "nim c -r -d:release --path:src test/test_kanti.nim test/sentences.txt test/expected.txt"
