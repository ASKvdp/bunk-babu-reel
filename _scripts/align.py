import wave, sys, numpy as np, os
os.environ["HF_HUB_OFFLINE"] = "1"
from faster_whisper import WhisperModel
w = wave.open(sys.argv[1]); a = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(np.float32) / 32768
a = np.interp(np.arange(0, len(a), w.getframerate() / 16000), np.arange(len(a)), a).astype(np.float32)
prompt = ("Aa okka roju school ki velladam valla, ipudu office lo ee acting nerchukovalsi vachindi! "
          "Enti, baaga busy ga unnav? Disturb cheyakandi sir! Pedda problem solve chesthunna, brain heat ayipothondi! "
          "Good, good! Carry on! Anna, ee chinna doubt cheppava? Ipudu kaadhu thammudu! Nenu USA client tho urgent meeting lo unna, tarvatha ra! "
          "Sorry anna, carry on! Pani raakapoyina parledhu, ee buildup maatram compulsory! Mee gang lo ilanti acting king evaro tag cheyandi!")
m = WhisperModel("small", device="cpu", compute_type="int8", cpu_threads=8)
segs, info = m.transcribe(a, language="en", initial_prompt=prompt, word_timestamps=True, vad_filter=False, beam_size=5)
for s in segs:
    print(f"[{s.start:.2f}-{s.end:.2f}] {s.text}", flush=True)
    for wd in s.words: print(f"   {wd.start:.2f}-{wd.end:.2f} {wd.word}", flush=True)
