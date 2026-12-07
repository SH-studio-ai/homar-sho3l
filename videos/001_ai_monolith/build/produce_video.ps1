$ErrorActionPreference = "Stop"
$epDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ws = $epDir
$ffmpeg = "C:\Users\karam_mohamed\.gemini\antigravity\brain\328ce3e6-a3db-4ebf-b7c7-b5fd9df0d5ce\scratch\tools\ffmpeg-9.1-essentials_build\bin\ffmpeg.exe"
$verifyDir = "$epDir\build\verify"
New-Item -ItemType Directory -Force -Path $verifyDir | Out-Null

$csharp = @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.IO;
using System.Runtime.InteropServices;

public class HomarVideoProducer
{
    const int W = 1080;
    const int H = 1920;
    const int FPS = 30;
    const double TOTAL_DUR = 26.4;
    const int TOTAL_FRAMES = 792; // 26.4 * 30

    // Timeline boundaries (seconds)
    const double T_S1_END = 5.2;
    const double T_S2_QUAKE_END = 6.4;
    const double T_S2_RISE_END = 8.2;
    const double T_S2_END = 11.4;
    const double T_S3_END = 16.8;
    const double T_S4_TIMER_START = 19.6;
    const double T_S4_DEFEAT = 22.8;

    static float Clamp01(float v) { return v < 0f ? 0f : (v > 1f ? 1f : v); }
    static float EaseOutCubic(float t) { t = Clamp01(t); float u = 1f - t; return 1f - u * u * u; }
    static float EaseOutBack(float t) { t = Clamp01(t); float c1 = 1.70158f; float c3 = c1 + 1f; float u = t - 1f; return 1f + c3 * u * u * u + c1 * u * u; }
    static float EaseInOutQuad(float t) { t = Clamp01(t); return t < 0.5f ? 2f * t * t : 1f - (float)Math.Pow(-2f * t + 2f, 2) / 2f; }

    public static Bitmap NormalizeWhite(Bitmap src, int threshold)
    {
        Bitmap bmp = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(bmp))
            g.DrawImage(src, 0, 0, src.Width, src.Height);

        BitmapData data = bmp.LockBits(new Rectangle(0, 0, bmp.Width, bmp.Height), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        int bytes = Math.Abs(data.Stride) * bmp.Height;
        byte[] buf = new byte[bytes];
        Marshal.Copy(data.Scan0, buf, 0, bytes);
        for (int i = 0; i < bytes; i += 4)
        {
            byte b = buf[i], g = buf[i + 1], r = buf[i + 2];
            if (r >= threshold && g >= threshold && b >= threshold)
            {
                buf[i] = 255; buf[i + 1] = 255; buf[i + 2] = 255; buf[i + 3] = 255;
            }
        }
        Marshal.Copy(buf, 0, data.Scan0, bytes);
        bmp.UnlockBits(data);
        return bmp;
    }

    public static Bitmap MakeExteriorWhiteTransparent(Bitmap src, int threshold)
    {
        int w = src.Width, h = src.Height;
        Bitmap bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(bmp))
            g.DrawImage(src, 0, 0, w, h);

        BitmapData data = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        int bytes = Math.Abs(data.Stride) * h;
        byte[] buf = new byte[bytes];
        Marshal.Copy(data.Scan0, buf, 0, bytes);

        // Flood-fill from all 4 border edges (plus interior hole of letter 'A' via seed scan)
        bool[] visited = new bool[w * h];
        Queue<int> q = new Queue<int>();
        Action<int, int> tryPush = (px, py) =>
        {
            if (px < 0 || px >= w || py < 0 || py >= h) return;
            int id = py * w + px;
            if (visited[id]) return;
            int idx = py * data.Stride + px * 4;
            int lum = (buf[idx + 2] * 3 + buf[idx + 1] * 6 + buf[idx]) / 10;
            if (lum >= threshold)
            {
                visited[id] = true;
                q.Enqueue(id);
            }
        };

        for (int x = 0; x < w; x++) { tryPush(x, 0); tryPush(x, h - 1); }
        for (int y = 0; y < h; y++) { tryPush(0, y); tryPush(w - 1, y); }
        // Also seed the clean white archway below crossbar of 'A' (center-bottom area)
        tryPush((int)(w * 0.33), (int)(h * 0.85));

        while (q.Count > 0)
        {
            int cur = q.Dequeue();
            int cx = cur % w;
            int cy = cur / w;
            int idx = cy * data.Stride + cx * 4;
            buf[idx + 3] = 0; // transparent exterior background
            tryPush(cx + 1, cy);
            tryPush(cx - 1, cy);
            tryPush(cx, cy + 1);
            tryPush(cx, cy - 1);
        }

        // Feather 1px anti-alias fringe on pixels adjacent to transparent exterior
        for (int y = 1; y < h - 1; y++)
        {
            for (int x = 1; x < w - 1; x++)
            {
                int id = y * w + x;
                if (visited[id]) continue;
                if (visited[id - 1] || visited[id + 1] || visited[id - w] || visited[id + w])
                {
                    int idx = y * data.Stride + x * 4;
                    int lum = (buf[idx + 2] * 3 + buf[idx + 1] * 6 + buf[idx]) / 10;
                    if (lum > 205) buf[idx + 3] = (byte)Math.Max(0, (245 - lum) * 6);
                }
            }
        }

        Marshal.Copy(buf, 0, data.Scan0, bytes);
        bmp.UnlockBits(data);
        return bmp;
    }

    public static Bitmap CropNonWhite(Bitmap src, int threshold)
    {
        BitmapData data = src.LockBits(new Rectangle(0, 0, src.Width, src.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        int bytes = Math.Abs(data.Stride) * src.Height;
        byte[] buf = new byte[bytes];
        Marshal.Copy(data.Scan0, buf, 0, bytes);
        int minX = src.Width, minY = src.Height, maxX = 0, maxY = 0;
        for (int y = 0; y < src.Height; y++)
        {
            int row = y * data.Stride;
            for (int x = 0; x < src.Width; x++)
            {
                int idx = row + x * 4;
                if (buf[idx] < threshold || buf[idx + 1] < threshold || buf[idx + 2] < threshold)
                {
                    if (x < minX) minX = x;
                    if (x > maxX) maxX = x;
                    if (y < minY) minY = y;
                    if (y > maxY) maxY = y;
                }
            }
        }
        src.UnlockBits(data);
        return src.Clone(new Rectangle(minX, minY, maxX - minX + 1, maxY - minY + 1), PixelFormat.Format32bppArgb);
    }

    public static void RebuildCleanScene3(string rawPath, string aiAssetPath, string outPath)
    {
        using (Bitmap raw0 = new Bitmap(rawPath))
        using (Bitmap raw = NormalizeWhite(raw0, 244))
        using (Bitmap ai0 = new Bitmap(aiAssetPath))
        using (Bitmap aiNorm = NormalizeWhite(ai0, 240))
        using (Bitmap aiCrop = CropNonWhite(aiNorm, 232))
        using (Bitmap aiTrans = MakeExteriorWhiteTransparent(aiCrop, 236))
        using (Bitmap canvas = new Bitmap(raw))
        {
            int w = raw.Width;
            using (Graphics g = Graphics.FromImage(canvas))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;

                // Cleanly erase old monolith completely down to the grey floor shadow
                Point[] erasePoly = new Point[] {
                    new Point(0, 0),
                    new Point(w, 0),
                    new Point(w, 805),
                    new Point(520, 825),
                    new Point(280, 845),
                    new Point(95, 862),
                    new Point(0, 838)
                };
                g.FillPolygon(Brushes.White, erasePoly);

                // Also softly brush light grey sketchy shadow strokes where old base sat so shadow stays seamless
                Random srng = new Random(123);
                using (Pen shPen = new Pen(Color.FromArgb(65, 130, 130, 130), 4.5f))
                {
                    shPen.StartCap = LineCap.Round; shPen.EndCap = LineCap.Round;
                    for (int i = 0; i < 42; i++)
                    {
                        float sx = 75 + (float)srng.NextDouble() * 590f;
                        float sy = 805 + (float)srng.NextDouble() * 50f - (sx / 768f) * 32f;
                        g.DrawLine(shPen, sx, sy, sx + 45f + (float)srng.NextDouble() * 40f, sy - 6f);
                    }
                }

                // Place crisp iconic stone "AI" seated solidly onto the shadow line
                int targetW = (int)(w * 0.80);
                int targetH = (int)(targetW * ((double)aiTrans.Height / aiTrans.Width));
                int targetX = (w - targetW) / 2 + 10;
                int targetY = 852 - targetH;
                g.DrawImage(aiTrans, targetX, targetY, targetW, targetH);
            }

            ImageCodecInfo jpgEncoder = null;
            foreach (var c in ImageCodecInfo.GetImageDecoders())
                if (c.FormatID == ImageFormat.Jpeg.Guid) jpgEncoder = c;
            EncoderParameters ep = new EncoderParameters(1);
            ep.Param[0] = new EncoderParameter(Encoder.Quality, 96L);
            canvas.Save(outPath, jpgEncoder, ep);
        }
    }

    // ==================== PROCEDURAL COMEDY & CINEMATIC SFX SYNTHESIZER ====================
    public static void SynthesizeSoundtrack(string wavPath)
    {
        int sr = 44100;
        int totalSamples = (int)(TOTAL_DUR * sr);
        double[] L = new double[totalSamples];
        double[] R = new double[totalSamples];
        Random rng = new Random(2026);

        Action<int, double, double> add = (idx, lVal, rVal) =>
        {
            if (idx >= 0 && idx < totalSamples) { L[idx] += lVal; R[idx] += rVal; }
        };

        // Helper: keyboard click (short filtered noise + wooden click transient)
        Action<double, double, double> addKeyClick = (timeSec, vol, pan) =>
        {
            int start = (int)(timeSec * sr);
            int len = (int)(0.022 * sr);
            double freq = 1400.0 + rng.NextDouble() * 1400.0;
            double lGain = vol * (0.5 - 0.5 * pan);
            double rGain = vol * (0.5 + 0.5 * pan);
            for (int i = 0; i < len; i++)
            {
                double t = (double)i / sr;
                double env = Math.Exp(-t * 210.0);
                double sig = (Math.Sin(2 * Math.PI * freq * t) * 0.45 + (rng.NextDouble() * 2 - 1) * 0.55) * env;
                add(start + i, sig * lGain, sig * rGain);
            }
        };

        // Helper: sparkle twinkle chime
        Action<double, double, double> addSparkle = (timeSec, freq, vol) =>
        {
            int start = (int)(timeSec * sr);
            int len = (int)(0.38 * sr);
            double pan = (rng.NextDouble() - 0.5) * 0.7;
            for (int i = 0; i < len; i++)
            {
                double t = (double)i / sr;
                double env = Math.Min(1.0, t / 0.008) * Math.Exp(-t * 8.5);
                double sig = (Math.Sin(2 * Math.PI * freq * t) + 0.35 * Math.Sin(2 * Math.PI * freq * 2.0 * t)) * env * vol;
                add(start + i, sig * (0.5 - 0.5 * pan), sig * (0.5 + 0.5 * pan));
            }
        };

        // 1) SCENE 1 (0.0s - 5.2s): Enthusiastic typing + creative sparkle chimes
        double kt = 0.12;
        while (kt < 5.05)
        {
            addKeyClick(kt, 0.24 + rng.NextDouble() * 0.12, (rng.NextDouble() - 0.5) * 0.6);
            kt += 0.065 + rng.NextDouble() * 0.055;
        }
        double[] pentatonic = { 1046.5, 1174.7, 1318.5, 1568.0, 1760.0, 2093.0 };
        for (double st = 0.45; st < 4.9; st += 0.55)
        {
            double f = pentatonic[rng.Next(pentatonic.Length)];
            addSparkle(st, f, 0.11);
            if (rng.NextDouble() > 0.45) addSparkle(st + 0.11, f * 1.25, 0.08);
        }

        // 2) SCENE 2 (5.2s - 11.4s): Earthquake rumble + cracking rocks + massive monolith slam + shock gasp
        {
            int sStart = (int)(5.2 * sr);
            int sEnd = (int)(9.4 * sr);
            double lp1 = 0, lp2 = 0;
            for (int i = sStart; i < sEnd; i++)
            {
                double t = (double)(i - sStart) / sr;
                double env = 0;
                if (t < 1.2) env = t / 1.2; // ramp up during floor crack
                else if (t < 3.0) env = 1.0; // full roar while AI stone rises
                else env = Math.Exp(-(t - 3.0) * 2.4); // decay after slam

                double white = rng.NextDouble() * 2 - 1;
                lp1 = lp1 * 0.965 + white * 0.035;
                lp2 = lp2 * 0.94 + lp1 * 0.06;
                double sub = Math.Sin(2 * Math.PI * (38.0 + 10.0 * Math.Sin(t * 7.5)) * t) * 0.45;
                double grind = (lp1 - lp2) * 3.8 * (t > 1.0 && t < 3.1 ? 1.0 : 0.35);
                double sig = (lp2 * 4.2 + sub + grind) * env * 0.55;
                add(i, sig * 0.96, sig * 1.04);
            }

            // Sharp stone crack transients (5.35s - 8.1s)
            double[] crackTimes = { 5.38, 5.68, 5.95, 6.22, 6.45, 6.72, 7.05, 7.38, 7.72, 7.98 };
            foreach (double ct in crackTimes)
            {
                int cs = (int)(ct * sr);
                int clen = (int)(0.16 * sr);
                double bp = 0, prev = 0;
                double amp = ct > 6.3 ? 0.52 : 0.36;
                for (int i = 0; i < clen; i++)
                {
                    double t = (double)i / sr;
                    double env = Math.Exp(-t * 28.0);
                    double n = rng.NextDouble() * 2 - 1;
                    bp = bp * 0.82 + (n - prev) * 0.35;
                    prev = n;
                    double rockThud = Math.Sin(2 * Math.PI * (140.0 * Math.Exp(-t * 14.0)) * t) * Math.Exp(-t * 22.0);
                    double sig = (bp * 1.4 + rockThud * 0.55) * env * amp;
                    double pan = (rng.NextDouble() - 0.5) * 0.7;
                    add(cs + i, sig * (0.5 - 0.5 * pan), sig * (0.5 + 0.5 * pan));
                }
            }

            // COLOSSAL MONOLITH SLAM at 8.18s
            int slamStart = (int)(8.18 * sr);
            int slamLen = (int)(1.3 * sr);
            double slp = 0;
            for (int i = 0; i < slamLen; i++)
            {
                double t = (double)i / sr;
                double f = 78.0 * Math.Exp(-t * 5.2) + 26.0;
                double boom = Math.Sin(2 * Math.PI * f * t) * Math.Exp(-t * 3.8);
                double n = rng.NextDouble() * 2 - 1;
                slp = slp * 0.90 + n * 0.10;
                double crunch = slp * Math.Exp(-t * 11.0) * 1.8;
                double sig = (boom * 0.85 + crunch * 0.55) * 0.85;
                add(slamStart + i, sig, sig);
            }

            // Cartoon shock stinger chord (8.40s - 11.3s): eerie dramatic tension drone
            int drStart = (int)(8.40 * sr);
            int drLen = (int)(3.0 * sr);
            for (int i = 0; i < drLen; i++)
            {
                double t = (double)i / sr;
                double env = Math.Min(1.0, t / 0.08) * Math.Exp(-t * 0.85);
                double sig = (Math.Sin(2 * Math.PI * 110.0 * t) * 0.35 +
                              Math.Sin(2 * Math.PI * 116.54 * t) * 0.28 + // minor 2nd tension!
                              Math.Sin(2 * Math.PI * 55.0 * t) * 0.45) * env * 0.24;
                add(drStart + i, sig, sig);
            }
        }

        // 3) SCENE 3 (11.4s - 16.8s): Frantic terrified typing + shivering + sweat drop pops + ominous low hum
        {
            int hStart = (int)(11.4 * sr);
            int hEnd = (int)(16.8 * sr);
            for (int i = hStart; i < hEnd; i++)
            {
                double t = (double)(i - hStart) / sr;
                double sig = (Math.Sin(2 * Math.PI * 55.0 * t) * 0.5 + Math.Sin(2 * Math.PI * 82.4 * t) * 0.2) * 0.12;
                add(i, sig, sig);
            }
            // Fast nervous panicked typing
            double nt = 11.48;
            while (nt < 16.70)
            {
                addKeyClick(nt, 0.28 + rng.NextDouble() * 0.14, (rng.NextDouble() - 0.5) * 0.8);
                nt += 0.038 + rng.NextDouble() * 0.035;
            }
            // Comic water-drop sweat pops
            for (double pt = 11.8; pt < 16.5; pt += 0.62)
            {
                int ps = (int)(pt * sr);
                int plen = (int)(0.075 * sr);
                double baseF = 420.0 + rng.NextDouble() * 240.0;
                double pan = (rng.NextDouble() - 0.5) * 0.7;
                for (int i = 0; i < plen; i++)
                {
                    double t = (double)i / sr;
                    double f = baseF + t * 4800.0;
                    double env = Math.Sin(Math.PI * t / 0.075) * Math.Exp(-t * 18.0);
                    double sig = Math.Sin(2 * Math.PI * f * t) * env * 0.22;
                    add(ps + i, sig * (0.5 - 0.5 * pan), sig * (0.5 + 0.5 * pan));
                }
            }
        }

        // 4) SCENE 4A (16.8s - 19.6s): Cane thumps + grumpy comic shout bursts ("اقروا الكود! اقروا الكود!")
        {
            // Wooden cane taps at 16.86s and 17.08s
            foreach (double tt in new double[] { 16.86, 17.08 })
            {
                int ts = (int)(tt * sr);
                int tlen = (int)(0.09 * sr);
                for (int i = 0; i < tlen; i++)
                {
                    double t = (double)i / sr;
                    double env = Math.Exp(-t * 48.0);
                    double sig = (Math.Sin(2 * Math.PI * 240.0 * t) * 0.6 + Math.Sin(2 * Math.PI * 610.0 * t) * 0.35 + (rng.NextDouble() * 2 - 1) * 0.2) * env * 0.48;
                    add(ts + i, sig, sig);
                }
            }
            // Two angry comic donkey-elder shout phrases synced to speech bubble bursts
            // Phrase 1: "اق-روا ال-كود!" (4 syllables starting 17.18s)
            // Phrase 2: "اق-روا ال-كود!" (louder, higher pitch starting 18.22s)
            double[][] syllables = new double[][] {
                new double[] { 17.18, 0.14, 210.0, 0.34 },
                new double[] { 17.34, 0.16, 255.0, 0.38 },
                new double[] { 17.53, 0.13, 225.0, 0.35 },
                new double[] { 17.68, 0.26, 295.0, 0.44 },

                new double[] { 18.20, 0.14, 235.0, 0.42 },
                new double[] { 18.36, 0.16, 285.0, 0.46 },
                new double[] { 18.55, 0.13, 250.0, 0.42 },
                new double[] { 18.70, 0.34, 335.0, 0.52 }
            };
            foreach (var sy in syllables)
            {
                int ss = (int)(sy[0] * sr);
                int slen = (int)(sy[1] * sr);
                double f0 = sy[2];
                double amp = sy[3];
                for (int i = 0; i < slen; i++)
                {
                    double t = (double)i / sr;
                    double u = (double)i / slen;
                    double env = Math.Min(1.0, u / 0.12) * Math.Min(1.0, (1.0 - u) / 0.18);
                    double vib = 1.0 + 0.04 * Math.Sin(2 * Math.PI * 19.0 * t) - 0.08 * u;
                    double f = f0 * vib;
                    // Grumpy brassy reed/cartoon-voice harmonics
                    double wave = Math.Sin(2 * Math.PI * f * t) * 0.55 +
                                  Math.Sin(2 * Math.PI * f * 2.0 * t) * 0.45 +
                                  Math.Sin(2 * Math.PI * f * 3.0 * t) * 0.32 +
                                  Math.Sin(2 * Math.PI * f * 4.0 * t) * 0.18 +
                                  Math.Sin(2 * Math.PI * f * 5.0 * t) * 0.10;
                    double sig = Math.Tanh(wave * 1.4) * env * amp * 0.55;
                    add(ss + i, sig, sig);
                }
            }
        }

        // 5) SCENE 4B (19.6s - 22.8s): Dramatic Red Timer Slam + Rapid Clock TICK-TOCK + Digital Countdown Beeps!
        {
            // Slam alert at 19.60s
            int alStart = (int)(19.60 * sr);
            int alLen = (int)(0.45 * sr);
            for (int i = 0; i < alLen; i++)
            {
                double t = (double)i / sr;
                double boom = Math.Sin(2 * Math.PI * (120.0 * Math.Exp(-t * 8.0) + 42.0) * t) * Math.Exp(-t * 6.5) * 0.65;
                double ding = (Math.Sin(2 * Math.PI * 880.0 * t) + 0.5 * Math.Sin(2 * Math.PI * 1320.0 * t)) * Math.Exp(-t * 9.0) * 0.38;
                add(alStart + i, boom + ding, boom + ding);
            }

            // Crisp fast mechanical clock TICK-TOCK every 0.30s from 19.65s to 26.0s (quieter after 22.8s)
            bool isTick = true;
            for (double clk = 19.65; clk < 26.1; clk += 0.30)
            {
                int cs = (int)(clk * sr);
                int clen = (int)(0.055 * sr);
                double vol = clk < 22.85 ? 0.52 : 0.18;
                double f1 = isTick ? 2150.0 : 1620.0;
                double f2 = isTick ? 920.0 : 680.0;
                for (int i = 0; i < clen; i++)
                {
                    double t = (double)i / sr;
                    double env = Math.Exp(-t * 95.0);
                    double sig = (Math.Sin(2 * Math.PI * f1 * t) * 0.55 + Math.Sin(2 * Math.PI * f2 * t) * 0.45 + (rng.NextDouble() * 2 - 1) * 0.25) * env * vol;
                    double pan = isTick ? -0.18 : 0.18;
                    add(cs + i, sig * (0.5 - 0.5 * pan), sig * (0.5 + 0.5 * pan));
                }
                isTick = !isTick;
            }

            // Urgent digital countdown BEEPS every 0.60s (00:05, 00:04, 00:03, 00:02, 00:01) + alarm at 00:00 (22.60s)
            double[] beepTimes = { 19.62, 20.20, 20.80, 21.40, 22.00 };
            int idxB = 0;
            foreach (double bt in beepTimes)
            {
                int bs = (int)(bt * sr);
                int blen = (int)(0.11 * sr);
                double bf = 1040.0 + idxB * 65.0; // rising pitch tension!
                for (int i = 0; i < blen; i++)
                {
                    double t = (double)i / sr;
                    double env = Math.Min(1.0, t / 0.004) * Math.Exp(-t * 14.0);
                    double sig = (Math.Sin(2 * Math.PI * bf * t) + 0.25 * Math.Sin(2 * Math.PI * bf * 3.0 * t)) * env * 0.30;
                    add(bs + i, sig, sig);
                }
                idxB++;
            }
            // Final buzzer at 22.60s ("00:00"!)
            int bzStart = (int)(22.60 * sr);
            int bzLen = (int)(0.30 * sr);
            for (int i = 0; i < bzLen; i++)
            {
                double t = (double)i / sr;
                double env = Math.Min(1.0, t / 0.005) * Math.Exp(-t * 5.0);
                double sq = Math.Sign(Math.Sin(2 * Math.PI * 660.0 * t)) * 0.4 + Math.Sin(2 * Math.PI * 1320.0 * t) * 0.5;
                double sig = sq * env * 0.28;
                add(bzStart + i, sig, sig);
            }
        }

        // 6) SCENE 4C (22.8s - 26.4s): Cane drops + belly-flop THUD + Classic Sad Cartoon Trombone ("Wah-wah-wah-waaaah")!
        {
            // Cane clatter bounces at 22.80s, 22.92s, 23.01s
            double[][] caneHits = new double[][] {
                new double[] { 22.80, 0.42, 520.0 },
                new double[] { 22.93, 0.28, 590.0 },
                new double[] { 23.02, 0.16, 650.0 }
            };
            foreach (var ch in caneHits)
            {
                int cs = (int)(ch[0] * sr);
                int clen = (int)(0.07 * sr);
                for (int i = 0; i < clen; i++)
                {
                    double t = (double)i / sr;
                    double env = Math.Exp(-t * 60.0);
                    double sig = (Math.Sin(2 * Math.PI * ch[2] * t) + 0.4 * Math.Sin(2 * Math.PI * ch[2] * 2.4 * t)) * env * ch[1];
                    add(cs + i, sig, sig);
                }
            }

            // Belly-flop SPLAT/THUD at 22.86s
            int thStart = (int)(22.86 * sr);
            int thLen = (int)(0.28 * sr);
            for (int i = 0; i < thLen; i++)
            {
                double t = (double)i / sr;
                double f = 140.0 * Math.Exp(-t * 14.0) + 42.0;
                double sig = (Math.Sin(2 * Math.PI * f * t) * 0.8 + (rng.NextDouble() * 2 - 1) * 0.25 * Math.Exp(-t * 25.0)) * Math.Exp(-t * 11.0) * 0.72;
                add(thStart + i, sig, sig);
            }

            // Sad Cartoon Trombone: D4 (293.66) -> C#4 (277.18) -> C4 (261.63) -> B3 (246.94 sliding down to 220)
            double[][] notes = new double[][] {
                new double[] { 23.22, 0.40, 293.66, 293.66 },
                new double[] { 23.66, 0.40, 277.18, 277.18 },
                new double[] { 24.10, 0.40, 261.63, 261.63 },
                new double[] { 24.54, 1.25, 246.94, 212.00 }
            };
            foreach (var n in notes)
            {
                int ns = (int)(n[0] * sr);
                int nlen = (int)(n[1] * sr);
                double fStart = n[2], fEnd = n[3];
                double phase = 0;
                for (int i = 0; i < nlen; i++)
                {
                    double t = (double)i / sr;
                    double u = (double)i / nlen;
                    double f = fStart + (fEnd - fStart) * (u * u);
                    if (n[1] > 0.8) f *= (1.0 + 0.022 * Math.Sin(2 * Math.PI * 5.5 * t)); // sad vibrato on final note
                    phase += 2 * Math.PI * f / sr;
                    double env = Math.Min(1.0, u / 0.08) * Math.Min(1.0, (1.0 - u) / 0.16);
                    // Warm brassy muted trombone timbre ("wah" envelope)
                    double wah = 0.65 + 0.35 * Math.Sin(Math.PI * Math.Min(1.0, u * 1.6));
                    double sig = (Math.Sin(phase) * 0.55 +
                                  Math.Sin(phase * 2.0) * 0.38 * wah +
                                  Math.Sin(phase * 3.0) * 0.24 * wah +
                                  Math.Sin(phase * 4.0) * 0.12 * wah) * env * 0.38;
                    add(ns + i, sig, sig);
                }
            }
        }

        // Normalize gently with soft tanh limiter and write 16-bit Stereo PCM WAV
        using (FileStream fs = new FileStream(wavPath, FileMode.Create))
        using (BinaryWriter bw = new BinaryWriter(fs))
        {
            int dataBytes = totalSamples * 4;
            bw.Write(System.Text.Encoding.ASCII.GetBytes("RIFF"));
            bw.Write(36 + dataBytes);
            bw.Write(System.Text.Encoding.ASCII.GetBytes("WAVE"));
            bw.Write(System.Text.Encoding.ASCII.GetBytes("fmt "));
            bw.Write(16);
            bw.Write((short)1); // PCM
            bw.Write((short)2); // Stereo
            bw.Write(sr);
            bw.Write(sr * 4);
            bw.Write((short)4);
            bw.Write((short)16);
            bw.Write(System.Text.Encoding.ASCII.GetBytes("data"));
            bw.Write(dataBytes);

            for (int i = 0; i < totalSamples; i++)
            {
                double lv = Math.Tanh(L[i] * 0.92);
                double rv = Math.Tanh(R[i] * 0.92);
                bw.Write((short)(lv * 32000.0));
                bw.Write((short)(rv * 32000.0));
            }
        }
    }

    // ==================== HAND-DRAWN DRAWING HELPERS ====================
    static void DrawSketchyLine(Graphics g, Pen p, float x1, float y1, float x2, float y2, Random rng, float wobble)
    {
        float mx = (x1 + x2) * 0.5f + (float)(rng.NextDouble() - 0.5) * wobble;
        float my = (y1 + y2) * 0.5f + (float)(rng.NextDouble() - 0.5) * wobble;
        g.DrawCurve(p, new PointF[] { new PointF(x1, y1), new PointF(mx, my), new PointF(x2, y2) }, 0.4f);
    }

    static void DrawSparkleStar(Graphics g, float cx, float cy, float rad, Color fillCol, float rotDeg, Random rng)
    {
        GraphicsState st = g.Save();
        g.TranslateTransform(cx, cy);
        g.RotateTransform(rotDeg);
        PointF[] pts = new PointF[8];
        for (int i = 0; i < 8; i++)
        {
            double ang = i * Math.PI / 4.0;
            float r = (i % 2 == 0) ? rad : rad * 0.36f;
            r += (float)(rng.NextDouble() - 0.5) * 2.5f;
            pts[i] = new PointF((float)(Math.Cos(ang) * r), (float)(Math.Sin(ang) * r));
        }
        using (SolidBrush br = new SolidBrush(fillCol))
        using (Pen ink = new Pen(Color.FromArgb(220, 25, 25, 25), 3.0f))
        {
            ink.LineJoin = LineJoin.Round;
            g.FillPolygon(br, pts);
            g.DrawPolygon(ink, pts);
        }
        g.Restore(st);
    }

    static void DrawSweatDrop(Graphics g, float cx, float cy, float size, float angleDeg, float alpha)
    {
        if (alpha <= 0.02f) return;
        GraphicsState st = g.Save();
        g.TranslateTransform(cx, cy);
        g.RotateTransform(angleDeg);
        using (GraphicsPath gp = new GraphicsPath())
        {
            gp.AddBezier(0, -size, size * 0.75f, size * 0.1f, size * 0.65f, size * 0.9f, 0, size * 0.9f);
            gp.AddBezier(0, size * 0.9f, -size * 0.65f, size * 0.9f, -size * 0.75f, size * 0.1f, 0, -size);
            int a = (int)(Clamp01(alpha) * 255);
            using (SolidBrush br = new SolidBrush(Color.FromArgb((int)(a * 0.78), 135, 210, 250)))
            using (Pen ink = new Pen(Color.FromArgb(a, 20, 25, 35), 3.2f))
            {
                ink.LineJoin = LineJoin.Round;
                g.FillPath(br, gp);
                g.DrawPath(ink, gp);
            }
        }
        g.Restore(st);
    }

    static void DrawHandDrawnSevenSegDigit(Graphics g, int digit, float x, float y, float w, float h, Random rng, float intensity)
    {
        bool[][] map = new bool[][] {
            new bool[]{true,true,true,true,true,true,false},
            new bool[]{false,true,true,false,false,false,false},
            new bool[]{true,true,false,true,true,false,true},
            new bool[]{true,true,true,true,false,false,true},
            new bool[]{false,true,true,false,false,true,true},
            new bool[]{true,false,true,true,false,true,true},
            new bool[]{true,false,true,true,true,true,true},
            new bool[]{true,true,true,false,false,false,false},
            new bool[]{true,true,true,true,true,true,true},
            new bool[]{true,true,true,true,false,true,true}
        };
        float t = w * 0.21f;
        float pad = t * 0.42f;
        float midY = y + h * 0.5f;

        Action<float, float, float, float, bool> drawSeg = (x1, y1, x2, y2, on) =>
        {
            if (!on)
            {
                using (Pen offPen = new Pen(Color.FromArgb(26, 210, 40, 40), t * 0.85f))
                {
                    offPen.StartCap = offPen.EndCap = LineCap.Round;
                    g.DrawLine(offPen, x1, y1, x2, y2);
                }
                return;
            }
            float j1 = (float)(rng.NextDouble() - 0.5) * 2.4f;
            float j2 = (float)(rng.NextDouble() - 0.5) * 2.4f;
            int gA1 = (int)(55 * intensity);
            int gA2 = (int)(110 * intensity);
            using (Pen glow1 = new Pen(Color.FromArgb(Math.Min(255, gA1), 255, 20, 20), t * 2.4f))
            using (Pen glow2 = new Pen(Color.FromArgb(Math.Min(255, gA2), 255, 35, 35), t * 1.55f))
            using (Pen core  = new Pen(Color.FromArgb(255, 228, 18, 18), t * 1.05f))
            using (Pen hot   = new Pen(Color.FromArgb(170, 255, 130, 110), t * 0.32f))
            {
                glow1.StartCap = glow1.EndCap = LineCap.Round;
                glow2.StartCap = glow2.EndCap = LineCap.Round;
                core.StartCap  = core.EndCap  = LineCap.Round;
                hot.StartCap   = hot.EndCap   = LineCap.Round;
                g.DrawLine(glow1, x1 + j1, y1 + j2, x2 - j1, y2 - j2);
                g.DrawLine(glow2, x1 + j1, y1 + j2, x2 - j1, y2 - j2);
                g.DrawLine(core,  x1 + j1, y1 + j2, x2 - j1, y2 - j2);
                g.DrawLine(hot,   x1, y1, x2, y2);
            }
        };

        bool[] segs = map[digit % 10];
        drawSeg(x + pad, y, x + w - pad, y, segs[0]);
        drawSeg(x + w, y + pad, x + w, midY - pad, segs[1]);
        drawSeg(x + w, midY + pad, x + w, y + h - pad, segs[2]);
        drawSeg(x + pad, y + h, x + w - pad, y + h, segs[3]);
        drawSeg(x, midY + pad, x, y + h - pad, segs[4]);
        drawSeg(x, y + pad, x, midY - pad, segs[5]);
        drawSeg(x + pad, midY, x + w - pad, midY, segs[6]);
    }

    static void DrawCountdownTimerOverlay(Graphics g, double t, Random boilRng)
    {
        float age = (float)(t - T_S4_TIMER_START);
        if (age < 0f) return;

        // Slam bounce scale on entrance (0.28s)
        float pop = age < 0.28f ? EaseOutBack(age / 0.28f) : 1.0f;
        if (pop < 0.05f) pop = 0.05f;
        // Countdown value: 5 -> 4 -> 3 -> 2 -> 1 -> 0 every 0.60s
        int secs = 5 - (int)(age / 0.60f);
        if (secs < 0) secs = 0;

        // Urgent pulsing glow when at 00:00 or right on tick
        float tickPulse = 1.0f - Clamp01((float)((age % 0.60) / 0.22));
        float urgency = (secs == 0) ? (0.70f + 0.50f * (float)Math.Abs(Math.Sin(age * 11.0))) : (0.85f + 0.35f * tickPulse);

        GraphicsState st = g.Save();
        float cx = W * 0.5f;
        float cy = 185f;
        g.TranslateTransform(cx, cy);
        float extraScale = (secs == 0) ? (1.0f + 0.03f * (float)Math.Sin(age * 14.0)) : (1.0f + 0.025f * tickPulse);
        g.ScaleTransform(pop * extraScale, pop * extraScale);
        g.TranslateTransform(-cx, -cy);

        RectangleF box = new RectangleF(130, 34, 820, 300);

        // Soft pulsing red glow halo
        for (int r = 6; r >= 1; r--)
        {
            int a = Math.Max(0, Math.Min(255, (int)(13 * (7 - r) * urgency)));
            using (Pen gp = new Pen(Color.FromArgb(a, 255, 25, 25), r * 10f))
            {
                gp.LineJoin = LineJoin.Round;
                g.DrawRectangle(gp, box.X, box.Y, box.Width, box.Height);
            }
        }

        // Paper-white sketchy fill with subtle red flash tint
        int tint = (secs == 0) ? (int)(228 + 18 * Math.Sin(age * 14.0)) : 246;
        using (SolidBrush bg = new SolidBrush(Color.FromArgb(248, 255, tint, tint)))
            g.FillRectangle(bg, box);

        // Hand-drawn wobbly red + black crayon border (4 sketchy edges each!)
        using (Pen redPen = new Pen(Color.FromArgb(235, 215, 20, 20), 8.0f))
        using (Pen inkPen = new Pen(Color.FromArgb(225, 28, 18, 18), 4.5f))
        {
            redPen.StartCap = redPen.EndCap = LineCap.Round;
            inkPen.StartCap = inkPen.EndCap = LineCap.Round;
            DrawSketchyLine(g, redPen, box.Left - 4, box.Top, box.Right + 4, box.Top, boilRng, 8f);
            DrawSketchyLine(g, redPen, box.Right, box.Top - 4, box.Right, box.Bottom + 4, boilRng, 8f);
            DrawSketchyLine(g, redPen, box.Right + 4, box.Bottom, box.Left - 4, box.Bottom, boilRng, 8f);
            DrawSketchyLine(g, redPen, box.Left, box.Bottom + 4, box.Left, box.Top - 4, boilRng, 8f);

            DrawSketchyLine(g, inkPen, box.Left + 6, box.Top + 7, box.Right - 6, box.Top + 7, boilRng, 5f);
            DrawSketchyLine(g, inkPen, box.Right - 7, box.Top + 6, box.Right - 7, box.Bottom - 6, boilRng, 5f);
            DrawSketchyLine(g, inkPen, box.Right - 6, box.Bottom - 7, box.Left + 6, box.Bottom - 7, boilRng, 5f);
            DrawSketchyLine(g, inkPen, box.Left + 7, box.Bottom - 6, box.Left + 7, box.Top + 6, boilRng, 5f);
        }

        // Arabic Title: "ميعاد التسليم"
        string deadlineText = "\u0645\u064A\u0639\u0627\u062F \u0627\u0644\u062A\u0633\u0644\u064A\u0645";
        using (Font fTitle = new Font("Simplified Arabic", 68f, FontStyle.Bold, GraphicsUnit.Pixel))
        using (StringFormat sf = new StringFormat(StringFormatFlags.DirectionRightToLeft))
        {
            sf.Alignment = StringAlignment.Center;
            sf.LineAlignment = StringAlignment.Center;
            RectangleF titleRect = new RectangleF(box.X, box.Y + 8, box.Width, 108);
            // Soft red glow
            using (SolidBrush glowBr = new SolidBrush(Color.FromArgb(Math.Max(0, Math.Min(255, (int)(50 * urgency))), 255, 25, 25)))
            {
                g.DrawString(deadlineText, fTitle, glowBr, new RectangleF(titleRect.X - 4, titleRect.Y, titleRect.Width, titleRect.Height), sf);
                g.DrawString(deadlineText, fTitle, glowBr, new RectangleF(titleRect.X + 4, titleRect.Y, titleRect.Width, titleRect.Height), sf);
                g.DrawString(deadlineText, fTitle, glowBr, new RectangleF(titleRect.X, titleRect.Y - 4, titleRect.Width, titleRect.Height), sf);
                g.DrawString(deadlineText, fTitle, glowBr, new RectangleF(titleRect.X, titleRect.Y + 4, titleRect.Width, titleRect.Height), sf);
            }
            // Crisp dark ink shadow for hand-drawn readability
            using (SolidBrush inkBr = new SolidBrush(Color.FromArgb(225, 40, 10, 10)))
                g.DrawString(deadlineText, fTitle, inkBr, new RectangleF(titleRect.X + 3.5f, titleRect.Y + 3.5f, titleRect.Width, titleRect.Height), sf);
            using (SolidBrush redBr = new SolidBrush(Color.FromArgb(255, 225, 16, 16)))
                g.DrawString(deadlineText, fTitle, redBr, titleRect, sf);
        }

        // Hand-drawn glowing red digital digits: 00:0X (flash off slightly on 00:00 blink)
        bool showDigits = !(secs == 0 && ((int)(age * 6.0) % 2 == 1) && age > 3.2f && age < 3.4f);
        if (showDigits)
        {
            float digW = 72f, digH = 122f, gap = 36f;
            float startX = 272f, digY = box.Y + 136f;
            DrawHandDrawnSevenSegDigit(g, 0, startX, digY, digW, digH, boilRng, urgency);
            DrawHandDrawnSevenSegDigit(g, 0, startX + digW + gap, digY, digW, digH, boilRng, urgency);

            float colonX = startX + 2 * digW + gap + 48f;
            bool colonOn = (secs == 0) || ((age % 0.60) < 0.42);
            if (colonOn)
            {
                using (SolidBrush gDot = new SolidBrush(Color.FromArgb(Math.Max(0, Math.Min(255, (int)(90 * urgency))), 255, 25, 25)))
                using (SolidBrush rDot = new SolidBrush(Color.FromArgb(255, 232, 18, 18)))
                {
                    g.FillEllipse(gDot, colonX - 18, digY + 24, 36, 36);
                    g.FillEllipse(gDot, colonX - 18, digY + 78, 36, 36);
                    g.FillEllipse(rDot, colonX - 10, digY + 32, 20, 20);
                    g.FillEllipse(rDot, colonX - 10, digY + 86, 20, 20);
                }
            }
            float rx = colonX + 44f;
            DrawHandDrawnSevenSegDigit(g, 0, rx, digY, digW, digH, boilRng, urgency);
            DrawHandDrawnSevenSegDigit(g, secs, rx + digW + gap, digY, digW, digH, boilRng, urgency);
        }

        // Sketchy radiating red alarm ticks around timer box
        using (Pen tickP = new Pen(Color.FromArgb((int)(200 * Clamp01(urgency)), 230, 20, 20), 5.5f))
        {
            tickP.StartCap = tickP.EndCap = LineCap.Round;
            DrawSketchyLine(g, tickP, 82, 80, 114, 102, boilRng, 4f);
            DrawSketchyLine(g, tickP, 68, 175, 108, 178, boilRng, 4f);
            DrawSketchyLine(g, tickP, 82, 275, 114, 255, boilRng, 4f);
            DrawSketchyLine(g, tickP, 998, 80, 966, 102, boilRng, 4f);
            DrawSketchyLine(g, tickP, 1012, 175, 972, 178, boilRng, 4f);
            DrawSketchyLine(g, tickP, 998, 275, 966, 255, boilRng, 4f);
        }

        g.Restore(st);
    }

    static void DrawShoutBubble(Graphics g, double t, Random boilRng)
    {
        if (t < 17.05 || t > 19.72) return;
        bool secondBurst = (t >= 18.12);
        float localAge = (float)(secondBurst ? (t - 18.12) : (t - 17.05));
        float pop = localAge < 0.22f ? EaseOutBack(localAge / 0.22f) : 1.0f;
        // Shrink out abruptly when timer appears
        if (t > 19.58) pop *= Clamp01((float)((19.72 - t) / 0.14));
        if (pop < 0.05f) return;

        float bx = 460f, by = secondBurst ? 1025f : 1070f;
        float bw = 560f, bh = secondBurst ? 225f : 155f;
        float cx = bx + bw * 0.5f, cy = by + bh * 0.5f;

        // Angry jitter during shouts
        float jx = (float)(boilRng.NextDouble() - 0.5) * (secondBurst ? 11f : 6f);
        float jy = (float)(boilRng.NextDouble() - 0.5) * (secondBurst ? 11f : 6f);

        GraphicsState st = g.Save();
        g.TranslateTransform(cx + jx, cy + jy);
        g.ScaleTransform(pop, pop);
        g.TranslateTransform(-cx, -cy);

        // Build hand-drawn comic spiky shout bubble polygon
        int spikes = 18;
        PointF[] poly = new PointF[spikes * 2];
        for (int i = 0; i < spikes * 2; i++)
        {
            double ang = (i * Math.PI) / spikes;
            float rx = bw * 0.5f * ((i % 2 == 0) ? 1.04f : 0.90f);
            float ry = bh * 0.5f * ((i % 2 == 0) ? 1.08f : 0.88f);
            rx += (float)(boilRng.NextDouble() - 0.5) * 10f;
            ry += (float)(boilRng.NextDouble() - 0.5) * 8f;
            poly[i] = new PointF(cx + (float)Math.Cos(ang) * rx, cy + (float)Math.Sin(ang) * ry);
        }

        // Tail pointing down-left to elderly donkey's open mouth (~525, 1365)
        PointF[] tail = new PointF[] {
            new PointF(610, by + bh - 18),
            new PointF(515, 1365),
            new PointF(680, by + bh - 12)
        };

        g.FillPolygon(Brushes.White, poly);
        g.FillPolygon(Brushes.White, tail);

        using (Pen ink1 = new Pen(Color.Black, 6.5f))
        using (Pen ink2 = new Pen(Color.FromArgb(190, 30, 30, 30), 3.0f))
        {
            ink1.LineJoin = LineJoin.Round;
            ink2.LineJoin = LineJoin.Round;
            g.DrawPolygon(ink1, poly);
            // Slightly offset second sketch stroke
            PointF[] poly2 = new PointF[poly.Length];
            for (int i = 0; i < poly.Length; i++)
                poly2[i] = new PointF(poly[i].X + 3.5f, poly[i].Y - 2.5f);
            g.DrawPolygon(ink2, poly2);

            // Cleanly join tail
            g.FillPolygon(Brushes.White, tail);
            g.DrawLine(ink1, tail[0], tail[1]);
            g.DrawLine(ink1, tail[1], tail[2]);
        }

        string text = secondBurst
            ? "\u0627\u0642\u0631\u0648\u0627 \u0627\u0644\u0643\u0648\u062F!\n\u0627\u0642\u0631\u0648\u0627 \u0627\u0644\u0643\u0648\u062F!"
            : "\u0627\u0642\u0631\u0648\u0627 \u0627\u0644\u0643\u0648\u062F!";
        using (Font fShout = new Font("Simplified Arabic", secondBurst ? 60f : 64f, FontStyle.Bold, GraphicsUnit.Pixel))
        using (StringFormat sf = new StringFormat(StringFormatFlags.DirectionRightToLeft))
        {
            sf.Alignment = StringAlignment.Center;
            sf.LineAlignment = StringAlignment.Center;
            RectangleF tr = new RectangleF(bx + 26, by + 10, bw - 52, bh - 20);
            g.DrawString(text, fShout, Brushes.Black, tr, sf);
        }

        g.Restore(st);
    }

    static void DrawSceneImage(Graphics g, Bitmap img, float scale, float offsetX, float offsetY, float rotDeg)
    {
        GraphicsState st = g.Save();
        g.TranslateTransform(W * 0.5f + offsetX, H * 0.5f + offsetY);
        if (Math.Abs(rotDeg) > 0.001f) g.RotateTransform(rotDeg);
        g.ScaleTransform(scale, scale);
        g.DrawImage(img, -W * 0.5f, -H * 0.5f, W, H);
        g.Restore(st);
    }

    // ==================== MAIN VIDEO RENDERER (PIPED TO FFMPEG) ====================
    public static void ProduceVideo(string ws, string ffmpegPath)
    {
        string s1Path = Path.Combine(ws, "scenes", "scene1_working.jpg");
        string s2Path = Path.Combine(ws, "scenes", "scene2_ai_erupting.jpg");
        string s3Raw  = Path.Combine(ws, "assets", "scene3_raw.jpg");
        string s3Path = Path.Combine(ws, "scenes", "scene3_prostrating.jpg");
        string s4aPath = Path.Combine(ws, "scenes", "scene4a_elder_shouting.jpg");
        string s4bPath = Path.Combine(ws, "scenes", "scene4b_elder_defeated.jpg");
        string aiAssetPath = Path.Combine(ws, "assets", "asset_stone_ai.jpg");
        string wavPath = Path.Combine(ws, "audio", "soundtrack.wav");
        string outMp4 = Path.Combine(ws, "output", "homar_sho3l_ai_short_9x16.mp4");
        string verifyDir = Path.Combine(ws, "build", "verify");

        Console.WriteLine("[1/3] Rebuilding clean Scene 3 with iconic stone AI...");
        RebuildCleanScene3(s3Raw, aiAssetPath, s3Path);

        Console.WriteLine("[2/3] Synthesizing multi-track SFX soundtrack (44.1kHz Stereo)...");
        SynthesizeSoundtrack(wavPath);

        Console.WriteLine("[3/3] Loading assets and streaming 792 animated 1080x1920 frames to FFmpeg...");
        Bitmap s1 = null, s2 = null, s3 = null, s4a = null, s4b = null, stoneAI = null;
        try
        {
            using (Bitmap b = new Bitmap(s1Path))  s1  = NormalizeWhite(b, 245);
            using (Bitmap b = new Bitmap(s2Path))  s2  = NormalizeWhite(b, 245);
            using (Bitmap b = new Bitmap(s3Path))  s3  = NormalizeWhite(b, 245);
            using (Bitmap b = new Bitmap(s4aPath)) s4a = NormalizeWhite(b, 245);
            using (Bitmap b = new Bitmap(s4bPath)) s4b = NormalizeWhite(b, 245);
            using (Bitmap b = new Bitmap(aiAssetPath))
            using (Bitmap n = NormalizeWhite(b, 242))
            using (Bitmap c = CropNonWhite(n, 232))
                stoneAI = MakeExteriorWhiteTransparent(c, 236);

            // Pre-generate deterministic animated particle seeds
            Random pRng = new Random(777);
            float[] confX = new float[22], confY = new float[22], confSpd = new float[22], confSz = new float[22], confPhase = new float[22];
            Color[] confCol = new Color[22];
            Color[] palette = {
                Color.FromArgb(245, 235, 65, 65),
                Color.FromArgb(245, 55, 160, 245),
                Color.FromArgb(245, 250, 200, 35),
                Color.FromArgb(245, 70, 195, 95),
                Color.FromArgb(245, 245, 130, 45),
                Color.FromArgb(245, 175, 85, 230)
            };
            for (int i = 0; i < 22; i++)
            {
                confX[i] = 75f + (float)pRng.NextDouble() * (W - 150f);
                confY[i] = 160f + (float)pRng.NextDouble() * 880f;
                confSpd[i] = 35f + (float)pRng.NextDouble() * 55f;
                confSz[i] = 14f + (float)pRng.NextDouble() * 18f;
                confPhase[i] = (float)(pRng.NextDouble() * Math.PI * 2);
                confCol[i] = palette[i % palette.Length];
            }

            // Launch FFmpeg process receiving raw BGRA 1080x1920 @ 30fps
            ProcessStartInfo psi = new ProcessStartInfo();
            psi.FileName = ffmpegPath;
            psi.Arguments = string.Format(
                "-y -f rawvideo -pix_fmt bgra -s {0}x{1} -r {2} -i - -i \"{3}\" " +
                "-c:v libx264 -preset medium -crf 18 -pix_fmt yuv420p " +
                "-c:a aac -b:a 192k -movflags +faststart -shortest \"{4}\"",
                W, H, FPS, wavPath, outMp4);
            psi.UseShellExecute = false;
            psi.RedirectStandardInput = true;
            psi.RedirectStandardError = true;
            psi.CreateNoWindow = true;

            Process ff = Process.Start(psi);
            string ffErr = "";
            ff.ErrorDataReceived += (sender, e) => { if (e.Data != null) ffErr += e.Data + "\n"; };
            ff.BeginErrorReadLine();

            Stream ffIn = ff.StandardInput.BaseStream;
            byte[] frameBytes = new byte[W * H * 4];

            // Verify keyframe indices to save as PNGs for visual inspection
            HashSet<int> saveVerify = new HashSet<int> { 45, 180, 225, 275, 420, 555, 635, 725 };

            using (Bitmap frame = new Bitmap(W, H, PixelFormat.Format32bppArgb))
            using (Graphics g = Graphics.FromImage(frame))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;

                for (int f = 0; f < TOTAL_FRAMES; f++)
                {
                    double t = (double)f / FPS;
                    int boilStep = f / 3; // 10fps authentic hand-drawn line boil
                    Random boilRng = new Random(boilStep * 9973 + 17);
                    float microX = (float)(boilRng.NextDouble() - 0.5) * 2.2f;
                    float microY = (float)(boilRng.NextDouble() - 0.5) * 2.2f;

                    g.Clear(Color.White);

                    // ==================== SCENE 1 (0.0s - 5.2s) ====================
                    if (t < T_S1_END)
                    {
                        float p = (float)(t / T_S1_END);
                        float scale = 1.00f + 0.048f * EaseInOutQuad(p);
                        float typeBob = (float)Math.Sin(t * 34.0) * 3.2f;
                        DrawSceneImage(g, s1, scale, microX, microY + typeBob * 0.5f, 0f);

                        // Animated colorful crayon sparkles & floating confetti scribbles
                        for (int i = 0; i < 22; i++)
                        {
                            float fy = confY[i] - (float)(t * confSpd[i]);
                            while (fy < 70f) fy += 880f;
                            float fx = confX[i] + (float)Math.Sin(t * 2.4 + confPhase[i]) * 26f;
                            float pulse = 0.72f + 0.28f * (float)Math.Sin(t * 6.0 + confPhase[i]);
                            if (i % 3 == 0)
                            {
                                DrawSparkleStar(g, fx, fy, confSz[i] * pulse, confCol[i], (float)(t * 35.0 + i * 25), boilRng);
                            }
                            else
                            {
                                using (Pen cp = new Pen(confCol[i], 6.5f))
                                {
                                    cp.StartCap = cp.EndCap = LineCap.Round;
                                    float ang = (float)(t * 1.8 + confPhase[i]);
                                    float dx = (float)Math.Cos(ang) * confSz[i] * 0.85f;
                                    float dy = (float)Math.Sin(ang) * confSz[i] * 0.85f;
                                    g.DrawLine(cp, fx - dx, fy - dy, fx + dx, fy + dy);
                                }
                            }
                        }

                        // Sketchy typing motion ticks near donkey's hooves/keyboard
                        if (boilStep % 2 == 0)
                        {
                            using (Pen tp = new Pen(Color.FromArgb(200, 30, 30, 30), 4.0f))
                            {
                                tp.StartCap = tp.EndCap = LineCap.Round;
                                DrawSketchyLine(g, tp, 435, 1525, 455, 1495, boilRng, 4f);
                                DrawSketchyLine(g, tp, 610, 1545, 635, 1515, boilRng, 4f);
                            }
                        }
                    }
                    // ==================== SCENE 2A: EARTHQUAKE & CRACKING FLOOR (5.2s - 6.4s) ====================
                    else if (t < T_S2_QUAKE_END)
                    {
                        float p = (float)((t - T_S1_END) / (T_S2_QUAKE_END - T_S1_END));
                        float amp = 5f + 28f * p * p;
                        Random shRng = new Random(f * 313 + 7);
                        float sx = (float)(shRng.NextDouble() - 0.5) * 2f * amp;
                        float sy = (float)(shRng.NextDouble() - 0.5) * 2f * amp;
                        float rot = (float)(shRng.NextDouble() - 0.5) * 2.2f * p;

                        DrawSceneImage(g, s1, 1.05f, sx, sy, rot);

                        // Growing jagged black ink earthquake cracks tearing across middle white floor (y ~ 860-1080)
                        using (Pen crackP = new Pen(Color.Black, 6.5f))
                        using (Pen motionP = new Pen(Color.FromArgb(180, 30, 30, 30), 3.8f))
                        {
                            crackP.LineJoin = LineJoin.Round;
                            crackP.StartCap = crackP.EndCap = LineCap.Round;
                            PointF[] mainCrack = {
                                new PointF(540, 1020), new PointF(430, 995), new PointF(340, 1045),
                                new PointF(210, 985), new PointF(80, 1030)
                            };
                            PointF[] rightCrack = {
                                new PointF(540, 1020), new PointF(660, 1050), new PointF(770, 990),
                                new PointF(890, 1035), new PointF(1010, 985)
                            };
                            int segs = Math.Max(1, (int)(p * 4.5f));
                            for (int i = 0; i < Math.Min(segs, mainCrack.Length - 1); i++)
                                g.DrawLine(crackP, mainCrack[i], mainCrack[i + 1]);
                            for (int i = 0; i < Math.Min(segs, rightCrack.Length - 1); i++)
                                g.DrawLine(crackP, rightCrack[i], rightCrack[i + 1]);

                            // Sketchy black vibration motion lines
                            for (int i = 0; i < 12; i++)
                            {
                                float vx = 80f + (float)shRng.NextDouble() * 920f;
                                float vy = 600f + (float)shRng.NextDouble() * 1100f;
                                g.DrawLine(motionP, vx, vy, vx + 36f, vy + (float)(shRng.NextDouble() - 0.5) * 12f);
                            }
                        }
                    }
                    // ==================== SCENE 2B: GIANT STONE "AI" ERUPTS UPWARD! (6.4s - 8.2s) ====================
                    else if (t < T_S2_RISE_END)
                    {
                        float p = (float)((t - T_S2_QUAKE_END) / (T_S2_RISE_END - T_S2_QUAKE_END));
                        float rise = EaseOutCubic(p);
                        Random shRng = new Random(f * 521 + 13);
                        float amp = 26f * (1.0f - 0.35f * p);
                        float sx = (float)(shRng.NextDouble() - 0.5) * 2f * amp;
                        float sy = (float)(shRng.NextDouble() - 0.5) * 2f * amp;

                        // Draw office below pushed slightly down as stone AI rises behind it
                        DrawSceneImage(g, s1, 1.04f, sx * 0.7f, 120f * rise + sy * 0.7f, (float)(shRng.NextDouble() - 0.5) * 1.4f);

                        // Growing sketchy hand-drawn diagonal grey crayon shadow cast downward over the office desks
                        int shAlpha = (int)(110 * rise);
                        using (Pen shPen = new Pen(Color.FromArgb(shAlpha, 120, 120, 125), 14f))
                        {
                            shPen.StartCap = shPen.EndCap = LineCap.Round;
                            for (int i = 0; i < 24; i++)
                            {
                                float syLine = 1045f + i * 18f * rise;
                                float xLeft = 140f - i * 4f + (float)(boilRng.NextDouble() - 0.5) * 35f;
                                float xRight = 940f + i * 4f + (float)(boilRng.NextDouble() - 0.5) * 35f;
                                g.DrawLine(shPen, xLeft, syLine + 16f, xRight, syLine - 16f);
                            }
                        }

                        // Clip region ABOVE ground crack line (y <= 1055) so giant stone "AI" physically ERUPTS UP out of the ground!
                        GraphicsState clipSt = g.Save();
                        g.SetClip(new RectangleF(0, 0, W, 1055));

                        int aiW = (int)(W * 0.84);
                        int aiH = (int)(aiW * ((double)stoneAI.Height / stoneAI.Width));
                        int aiX = (W - aiW) / 2 + (int)(sx * 0.5f);
                        float startY = 1070f;
                        float endY = 1045f - aiH;
                        float curY = startY + (endY - startY) * rise + sy * 0.4f;
                        g.DrawImage(stoneAI, aiX, curY, aiW, aiH);

                        g.Restore(clipSt);

                        // Sketchy opaque white-grey cartoon dust puffs hiding the eruption crack seamlessly
                        using (SolidBrush dustBr = new SolidBrush(Color.FromArgb(245, 236, 236, 240)))
                        using (Pen dustPen = new Pen(Color.FromArgb(215, 45, 45, 50), 4.0f))
                        {
                            for (int i = 0; i < 10; i++)
                            {
                                float dx = 85f + i * 100f + (float)(boilRng.NextDouble() - 0.5) * 18f;
                                float dy = 1045f - 28f * (float)Math.Sin(p * Math.PI) + (i % 2) * 22f;
                                float dr = 46f + (i % 3) * 18f;
                                g.FillEllipse(dustBr, dx - dr, dy - dr * 0.65f, dr * 2, dr * 1.3f);
                                g.DrawEllipse(dustPen, dx - dr, dy - dr * 0.65f, dr * 2, dr * 1.3f);
                            }
                        }
                        // Animated sketchy grey stone debris erupting outward from the crack!
                        for (int i = 0; i < 14; i++)
                        {
                            double ang = Math.PI + (i / 13.0) * Math.PI;
                            float dist = (150f + (i % 4) * 90f) * p;
                            float px = 540f + (float)Math.Cos(ang) * dist * 1.25f + (i - 7) * 32f;
                            float py = 1035f + (float)Math.Sin(ang) * dist + 280f * p * p;
                            float rad = 11f + (i % 3) * 8f;
                            using (SolidBrush rockBr = new SolidBrush(Color.FromArgb(245, 160, 160, 165)))
                            using (Pen inkP = new Pen(Color.Black, 3.8f))
                            {
                                g.FillEllipse(rockBr, px - rad, py - rad * 0.8f, rad * 2, rad * 1.6f);
                                g.DrawEllipse(inkP, px - rad, py - rad * 0.8f, rad * 2, rad * 1.6f);
                            }
                        }
                        // Bold cracked ground rim
                        using (Pen crk = new Pen(Color.Black, 7.5f))
                        {
                            crk.LineJoin = LineJoin.Round;
                            g.DrawLines(crk, new PointF[] {
                                new PointF(40, 1055), new PointF(210, 1020), new PointF(390, 1068),
                                new PointF(560, 1032), new PointF(760, 1070), new PointF(920, 1028), new PointF(1045, 1058)
                            });
                        }
                    }
                    // ==================== SCENE 2C: SHOCKED OFFICE UNDER TOWERING STONE "AI" (8.2s - 11.4s) ====================
                    else if (t < T_S2_END)
                    {
                        float age = (float)(t - T_S2_RISE_END);
                        float p = age / (float)(T_S2_END - T_S2_RISE_END);
                        // Heavy landing recoil shake decaying fast over 0.45s
                        float shakeEnv = age < 0.45f ? (1.0f - age / 0.45f) : 0f;
                        Random shRng = new Random(f * 733 + 5);
                        float sx = (float)(shRng.NextDouble() - 0.5) * 34f * shakeEnv;
                        float sy = (float)(shRng.NextDouble() - 0.5) * 42f * shakeEnv;
                        float scale = 1.00f + 0.055f * EaseInOutQuad(p);

                        DrawSceneImage(g, s2, scale, sx + microX, sy + microY, 0f);

                        // Brief 2-frame impact white flash right at landing
                        if (age < 0.08f)
                        {
                            int fa = (int)(175 * (1.0f - age / 0.08f));
                            using (SolidBrush fl = new SolidBrush(Color.FromArgb(fa, 255, 255, 255)))
                                g.FillRectangle(fl, 0, 0, W, H);
                        }

                        // Subtle flickering shock exclamation lines & sweat drops around shocked coworkers
                        if (age > 0.35f)
                        {
                            float sw = (age - 0.35f) % 1.1f;
                            DrawSweatDrop(g, 430 - sw * 35f, 1470 - sw * 25f + sw * sw * 70f, 16f, -25f, 1f - sw);
                            DrawSweatDrop(g, 640 + sw * 32f, 1465 - sw * 20f + sw * sw * 65f, 15f, 25f, 1f - sw);
                        }
                    }
                    // ==================== SCENE 3: PROSTRATING IN FEAR TYPING (11.4s - 16.8s) ====================
                    else if (t < T_S3_END)
                    {
                        float age = (float)(t - T_S2_END);
                        float p = age / (float)(T_S3_END - T_S2_END);
                        float scale = 1.00f + 0.045f * EaseInOutQuad(p);

                        // Draw upper half (monolith) smoothly with ominous slow zoom
                        GraphicsState topSt = g.Save();
                        g.SetClip(new RectangleF(0, 0, W, 1185));
                        DrawSceneImage(g, s3, scale, microX * 0.5f, microY * 0.5f, 0f);
                        g.Restore(topSt);

                        // Draw lower half (prostrating terrified coworkers) with rapid panicked trembling!
                        float tremX = (float)Math.Sin(age * 68.0) * 5.5f;
                        float tremY = (float)Math.Cos(age * 54.0) * 3.8f;
                        GraphicsState botSt = g.Save();
                        g.SetClip(new RectangleF(0, 1182, W, H - 1182));
                        DrawSceneImage(g, s3, scale, tremX, tremY, 0f);
                        g.Restore(botSt);

                        // Animated flying blue sweat drops arcing off their heads!
                        for (int i = 0; i < 6; i++)
                        {
                            float cyc = (float)((age * 1.15 + i * 0.19) % 1.0);
                            float baseX = (i == 0 || i == 1) ? 535f : (i == 2 ? 255f : (i == 3 ? 785f : (i == 4 ? 915f : 195f)));
                            float baseY = (i == 0 || i == 1) ? 1480f : (i == 2 ? 1560f : (i == 3 ? 1465f : (i == 4 ? 1310f : 1380f)));
                            float dir = (i % 2 == 0) ? -1f : 1f;
                            float px = baseX + dir * (25f + cyc * 95f);
                            float py = baseY - 75f * cyc + 120f * cyc * cyc;
                            float alpha = cyc < 0.75f ? 1f : (1f - (cyc - 0.75f) / 0.25f);
                            DrawSweatDrop(g, px, py, 16f, dir * 32f, alpha);
                        }

                        // Flickering sketchy shiver arcs at 10fps
                        if (boilStep % 2 == 0)
                        {
                            using (Pen shP = new Pen(Color.FromArgb(190, 25, 25, 25), 4.0f))
                            {
                                shP.StartCap = shP.EndCap = LineCap.Round;
                                g.DrawArc(shP, 385, 1460, 40, 110, 130, 100);
                                g.DrawArc(shP, 645, 1460, 40, 110, -50, 100);
                            }
                        }
                    }
                    // ==================== SCENE 4A & 4B: ELDERLY DONKEY SHOUTS -> RED TIMER -> DEFEAT! (16.8s - 26.4s) ====================
                    else
                    {
                        bool defeated = (t >= T_S4_DEFEAT);
                        float s4Age = (float)(t - T_S3_END);

                        if (!defeated)
                        {
                            // Subtle energetic entrance bounce for 0.22s
                            float ent = s4Age < 0.22f ? EaseOutCubic(s4Age / 0.22f) : 1.0f;
                            float entX = (1.0f - ent) * -55f;
                            // Angry shout shake during "اقروا الكود!" bursts (17.15-17.95 and 18.20-19.05)
                            bool shouting = (t >= 17.15 && t <= 17.98) || (t >= 18.18 && t <= 19.12);
                            float shoutShakeX = shouting ? (float)Math.Sin(t * 75.0) * 6.5f : 0f;
                            float shoutShakeY = shouting ? (float)Math.Cos(t * 62.0) * 5.0f : 0f;

                            // Timer slam shock shake right at 19.60s
                            float slamAge = (float)(t - T_S4_TIMER_START);
                            float slamShake = (slamAge >= 0f && slamAge < 0.28f) ? (1.0f - slamAge / 0.28f) * 22f : 0f;
                            float slY = slamShake > 0 ? (float)Math.Sin(slamAge * 95.0) * slamShake : 0f;

                            // Subtle slow zoom-in as timer ticks down
                            float zoom = (t < T_S4_TIMER_START) ? 1.00f : (1.00f + 0.035f * Clamp01((float)((t - T_S4_TIMER_START) / 3.2)));
                            DrawSceneImage(g, s4a, zoom, entX + shoutShakeX + microX, shoutShakeY + slY + microY, 0f);

                            // Comic shout speech bubble ("اقروا الكود! اقروا الكود!")
                            DrawShoutBubble(g, t, boilRng);

                            // Giant glowing red countdown timer "ميعاد التسليم" above stone "AI"
                            if (t >= T_S4_TIMER_START)
                            {
                                DrawCountdownTimerOverlay(g, t, boilRng);
                                // Shock sweat drops popping off elderly donkey when he sees the red timer!
                                float shockT = (float)((t - T_S4_TIMER_START) % 0.85);
                                DrawSweatDrop(g, 330 - shockT * 45f, 1340 - shockT * 30f + shockT * shockT * 95f, 17f, -28f, 1f - shockT);
                                DrawSweatDrop(g, 565 + shockT * 45f, 1340 - shockT * 25f + shockT * shockT * 95f, 17f, 28f, 1f - shockT);
                            }
                        }
                        else
                        {
                            // BEAT 4C: Elderly donkey drops cane & collapses flat on his belly!
                            float defAge = (float)(t - T_S4_DEFEAT);
                            // Comedic SPLAT thud bounce for first 0.24s
                            float thudY = defAge < 0.24f ? (float)Math.Sin(defAge * 45.0) * 24f * (1f - defAge / 0.24f) : 0f;
                            // Slow gentle pull-back holding the hilarious punchline
                            float zoom = 1.035f - 0.035f * EaseOutCubic(Clamp01(defAge / 2.2f));
                            DrawSceneImage(g, s4b, zoom, microX, thudY + microY, 0f);

                            // Red glowing "ميعاد التسليم" timer continues flashing 00:00 above the stone AI!
                            DrawCountdownTimerOverlay(g, t, boilRng);

                            // Sad little animated dripping blue tear & defeat sweat drop beside collapsed elderly donkey
                            float tearCyc = (float)((defAge * 0.75) % 1.0);
                            DrawSweatDrop(g, 365f, 1625f + tearCyc * 65f, 13f, 0f, tearCyc < 0.8f ? 0.95f : (1f - (tearCyc - 0.8f) / 0.2f));
                            DrawSweatDrop(g, 435f + tearCyc * 18f, 1595f + tearCyc * 50f, 12f, 12f, tearCyc < 0.75f ? 0.90f : (1f - (tearCyc - 0.75f) / 0.25f));
                        }
                    }

                    // Save keyframe verification snapshots
                    if (saveVerify.Contains(f))
                    {
                        frame.Save(Path.Combine(verifyDir, string.Format("frame_{0:D4}.png", f)), ImageFormat.Png);
                    }

                    // Copy BGRA pixels directly to FFmpeg stdin
                    BitmapData fd = frame.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
                    Marshal.Copy(fd.Scan0, frameBytes, 0, frameBytes.Length);
                    frame.UnlockBits(fd);
                    ffIn.Write(frameBytes, 0, frameBytes.Length);

                    if (f % 120 == 0 || f == TOTAL_FRAMES - 1)
                        Console.WriteLine(string.Format("Rendered frame {0}/{1} ({2:F1}s)", f + 1, TOTAL_FRAMES, t));
                }
            }

            ffIn.Flush();
            ffIn.Close();
            ff.WaitForExit();
            if (ff.ExitCode != 0)
            {
                throw new Exception("FFmpeg failed with exit code " + ff.ExitCode + ":\n" + ffErr);
            }
            Console.WriteLine("SUCCESS! Final video rendered to: " + outMp4);
        }
        finally
        {
            if (s1 != null) s1.Dispose();
            if (s2 != null) s2.Dispose();
            if (s3 != null) s3.Dispose();
            if (s4a != null) s4a.Dispose();
            if (s4b != null) s4b.Dispose();
            if (stoneAI != null) stoneAI.Dispose();
        }
    }
}
'@

Add-Type -TypeDefinition $csharp -ReferencedAssemblies System.Drawing
[HomarVideoProducer]::ProduceVideo($ws, $ffmpeg)
