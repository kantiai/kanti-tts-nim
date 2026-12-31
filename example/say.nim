import std/os
import kanti_tts

let text = if paramCount() >= 1: paramStr(1) else: "Your coffee is ready."
let outPath = if paramCount() >= 2: paramStr(2) else: "kanti.wav"
wavToFile(text, outPath)
echo "Wrote ", outPath, " (kanti ", version(), ", ", SampleRate, " Hz)"
