## A small English voice that speaks offline: text to speech (TTS) in 254 KB, voice included.
##
## Hear it at https://kantiai.com/?utm_source=nimble&utm_medium=listing
import std/[os, strutils]

const vendor = currentSourcePath().parentDir() / "kanti_tts" / "vendor"

{.passC: "-O3 -ffp-contract=off -I" & quoteShell(vendor) & " -DKT_WEIGHTS=\\\"kt_weights.h\\\"".}
when defined(windows):
  {.passL: "-lm".}
else:
  {.passL: "-lm -lpthread".}
{.compile: "kanti_tts/vendor/kanti_lib.c".}
{.compile: "kanti_tts/vendor/kt.c".}
{.compile: "kanti_tts/vendor/g2p.c".}

const
  SampleRate* = 24000
  DefaultSeed* = 0x5EED1234'u32
  Hop* = 192

type
  KantiError* = object of CatchableError
    code*: cint

  KantiStreamCb = proc(pcm: ptr int16, count: csize_t, user: pointer): cint {.cdecl.}

proc c_kanti_version(): cstring {.importc: "kanti_version".}
proc c_kanti_strerror(err: cint): cstring {.importc: "kanti_strerror".}
proc c_kanti_init(): cint {.importc: "kanti_init".}
proc c_kanti_say(text: cstring, seed: uint32, outPcm: ptr ptr int16, outLen: ptr csize_t): cint {.importc: "kanti_say".}
proc c_kanti_wav(text: cstring, seed: uint32, outWav: ptr ptr uint8, outLen: ptr csize_t): cint {.importc: "kanti_wav".}
proc c_kanti_wav_to_file(text: cstring, seed: uint32, path: cstring): cint {.importc: "kanti_wav_to_file".}
proc c_kanti_stream(text: cstring, seed: uint32, cb: KantiStreamCb, user: pointer): cint {.importc: "kanti_stream".}
proc c_kanti_free(p: pointer) {.importc: "kanti_free".}

proc raiseKantiError(code: cint) {.noreturn.} =
  var e = newException(KantiError, $c_kanti_strerror(code))
  e.code = code
  raise e

proc version*(): string =
  $c_kanti_version()

proc init*() =
  let err = c_kanti_init()
  if err != 0: raiseKantiError(err)

proc say*(text: string, seed: uint32 = DefaultSeed): seq[int16] =
  if text.strip().len == 0:
    raiseKantiError(-2)
  var raw: ptr int16 = nil
  var n: csize_t = 0
  let err = c_kanti_say(text.cstring, seed, addr raw, addr n)
  if err != 0:
    if raw != nil: c_kanti_free(raw)
    raiseKantiError(err)
  defer: c_kanti_free(raw)
  result = newSeq[int16](n.int)
  if n > 0:
    copyMem(addr result[0], raw, n.int * sizeof(int16))

proc wav*(text: string, seed: uint32 = DefaultSeed): seq[uint8] =
  if text.strip().len == 0:
    raiseKantiError(-2)
  var raw: ptr uint8 = nil
  var n: csize_t = 0
  let err = c_kanti_wav(text.cstring, seed, addr raw, addr n)
  if err != 0:
    if raw != nil: c_kanti_free(raw)
    raiseKantiError(err)
  defer: c_kanti_free(raw)
  result = newSeq[uint8](n.int)
  if n > 0:
    copyMem(addr result[0], raw, n.int)

proc wavToFile*(text: string, path: string, seed: uint32 = DefaultSeed) =
  if text.strip().len == 0:
    raiseKantiError(-2)
  let err = c_kanti_wav_to_file(text.cstring, seed, path.cstring)
  if err != 0: raiseKantiError(err)

type
  StreamClosure = ref object
    cb: proc(chunk: openArray[int16]): bool

proc streamTrampoline(pcm: ptr int16, count: csize_t, user: pointer): cint {.cdecl.} =
  if count == 0: return 0
  let st = cast[StreamClosure](user)
  let arr = cast[ptr UncheckedArray[int16]](pcm)
  if st.cb(toOpenArray(arr, 0, count.int - 1)): 0 else: 1

proc stream*(text: string, onSamples: proc(chunk: openArray[int16]): bool, seed: uint32 = DefaultSeed): int =
  if text.strip().len == 0:
    raiseKantiError(-2)
  var st = StreamClosure(cb: onSamples)
  let r = c_kanti_stream(text.cstring, seed, streamTrampoline, cast[pointer](st))
  if r < 0: raiseKantiError(r)
  r.int
