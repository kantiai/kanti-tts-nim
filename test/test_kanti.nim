import std/[os, strutils]
import kanti_tts

proc fnv1aPcm(pcm: openArray[int16], init: uint32 = 2166136261'u32): uint32 =
  var sum = init
  for s in pcm:
    let v = cast[uint16](s)
    sum = (sum xor uint32(v and 0xFF'u16)) * 16777619'u32
    sum = (sum xor uint32(v shr 8)) * 16777619'u32
  sum

proc fnv1aBytes(buf: openArray[uint8]): uint32 =
  var sum = 2166136261'u32
  for b in buf:
    sum = (sum xor uint32(b)) * 16777619'u32
  sum

doAssert SampleRate == 24000
doAssert DefaultSeed == 0x5EED1234'u32

var gotEmpty = false
try:
  discard say("   \t\n")
except KantiError as e:
  gotEmpty = (e.code == -2)
doAssert gotEmpty, "expected KantiError(-2) for empty text"

var abortCalls = 0
var gotAbort = false
try:
  discard stream("Hello, welcome to Kanti.", proc(chunk: openArray[int16]): bool =
    inc abortCalls
    false
  )
except KantiError as e:
  gotAbort = (e.code == -5)
doAssert gotAbort and abortCalls == 1, "expected abort after 1 chunk"

let sentPath = if paramCount() >= 1: paramStr(1) else: "../test/sentences.txt"
let expPath = if paramCount() >= 2: paramStr(2) else: "../test/expected.txt"

let sentences = readFile(sentPath).strip(leading = false).splitLines()
let expected = readFile(expPath).strip(leading = false).splitLines()
doAssert sentences.len == 50 and expected.len == 50

for i in 0 ..< 50:
  let line = sentences[i]
  let parts = expected[i].splitWhitespace()
  let idx = parseInt(parts[0])
  let expN = parseInt(parts[1])
  let expH = uint32(parseBiggestUInt(parts[2]))

  let pcm = say(line)
  doAssert pcm.len == expN and fnv1aPcm(pcm) == expH, "say mismatch at line " & $idx

  var sh = 2166136261'u32
  let sn = stream(line, proc(chunk: openArray[int16]): bool =
    sh = fnv1aPcm(chunk, sh)
    true
  )
  doAssert sn == expN and sh == expH, "stream mismatch at line " & $idx

  let w = wav(line)
  doAssert w.len == 44 + expN * 2 and w[0] == uint8('R') and fnv1aBytes(w[44 .. ^1]) == expH,
    "wav mismatch at line " & $idx

echo "kanti-nim: 50 of 50 sentences match sample for sample (libkanti ", version(), ")"
