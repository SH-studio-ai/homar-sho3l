$ErrorActionPreference = "Stop"
$ws = "d:\Download\homar_sho3'l"

$csharp = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.Runtime.InteropServices;

public class ScenePrep
{
    public static Bitmap NormalizeWhite(Bitmap src, int threshold = 244)
    {
        Bitmap bmp = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.DrawImage(src, 0, 0, src.Width, src.Height);
        }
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

    public static void MultiplyOver(Bitmap dst, Bitmap src, int dx, int dy, int dw, int dh)
    {
        Bitmap scaled = new Bitmap(dw, dh, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(scaled))
        {
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.Clear(Color.White);
            g.DrawImage(src, 0, 0, dw, dh);
        }

        BitmapData dData = dst.LockBits(new Rectangle(0, 0, dst.Width, dst.Height), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        BitmapData sData = scaled.LockBits(new Rectangle(0, 0, scaled.Width, scaled.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);

        byte[] dBuf = new byte[Math.Abs(dData.Stride) * dst.Height];
        byte[] sBuf = new byte[Math.Abs(sData.Stride) * scaled.Height];
        Marshal.Copy(dData.Scan0, dBuf, 0, dBuf.Length);
        Marshal.Copy(sData.Scan0, sBuf, 0, sBuf.Length);

        for (int y = 0; y < dh; y++)
        {
            int ty = dy + y;
            if (ty < 0 || ty >= dst.Height) continue;
            for (int x = 0; x < dw; x++)
            {
                int tx = dx + x;
                if (tx < 0 || tx >= dst.Width) continue;
                int di = ty * dData.Stride + tx * 4;
                int si = y * sData.Stride + x * 4;

                int sb = sBuf[si], sg = sBuf[si + 1], sr = sBuf[si + 2];
                if (sr >= 245 && sg >= 245 && sb >= 245) continue;

                dBuf[di]     = (byte)((dBuf[di]     * sb) / 255);
                dBuf[di + 1] = (byte)((dBuf[di + 1] * sg) / 255);
                dBuf[di + 2] = (byte)((dBuf[di + 2] * sr) / 255);
            }
        }

        Marshal.Copy(dBuf, 0, dData.Scan0, dBuf.Length);
        dst.UnlockBits(dData);
        scaled.UnlockBits(sData);
        scaled.Dispose();
    }

    public static void BuildCleanScene3(string rawPath, string aiAssetPath, string outPath)
    {
        using (Bitmap raw0 = new Bitmap(rawPath))
        using (Bitmap raw = NormalizeWhite(raw0, 244))
        using (Bitmap ai0 = new Bitmap(aiAssetPath))
        using (Bitmap ai = NormalizeWhite(ai0, 242))
        {
            int w = raw.Width;
            int h = raw.Height;
            // Find bounding box of the stone AI in aiAssetPath
            int minX = ai.Width, minY = ai.Height, maxX = 0, maxY = 0;
            for (int y = 0; y < ai.Height; y++)
            {
                for (int x = 0; x < ai.Width; x++)
                {
                    Color c = ai.GetPixel(x, y);
                    if (c.R < 235 || c.G < 235 || c.B < 235)
                    {
                        if (x < minX) minX = x;
                        if (x > maxX) maxX = x;
                        if (y < minY) minY = y;
                        if (y > maxY) maxY = y;
                    }
                }
            }
            Rectangle crop = new Rectangle(minX, minY, maxX - minX + 1, maxY - minY + 1);
            using (Bitmap aiCropped = ai.Clone(crop, PixelFormat.Format32bppArgb))
            using (Bitmap canvas = new Bitmap(raw))
            {
                // Erase the old stone monolith above the ground shadow line in scene3_raw
                // In scene3_raw (768x1376), the monolith base touches the shadow around y = 825 (left) to y = 790 (right)
                using (Graphics g = Graphics.FromImage(canvas))
                {
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    Point[] erasePoly = new Point[] {
                        new Point(0, 0),
                        new Point(w, 0),
                        new Point(w, 770),
                        new Point(500, 795),
                        new Point(110, 835),
                        new Point(0, 815)
                    };
                    g.FillPolygon(Brushes.White, erasePoly);
                }

                // Place crisp iconic stone "AI" cleanly aligned onto the shadow baseline
                int targetW = (int)(w * 0.78);
                int targetH = (int)(targetW * ((double)aiCropped.Height / aiCropped.Width));
                int targetX = (w - targetW) / 2 + 12;
                int targetY = 820 - targetH;

                MultiplyOver(canvas, aiCropped, targetX, targetY, targetW, targetH);

                // Save high-quality JPG
                ImageCodecInfo jpgEncoder = null;
                foreach (var c in ImageCodecInfo.GetImageDecoders())
                    if (c.FormatID == ImageFormat.Jpeg.Guid) jpgEncoder = c;
                EncoderParameters ep = new EncoderParameters(1);
                ep.Param[0] = new EncoderParameter(Encoder.Quality, 96L);
                canvas.Save(outPath, jpgEncoder, ep);
            }
        }
    }

    public static void DrawHandDrawnSevenSegDigit(Graphics g, int digit, float x, float y, float w, float h, Random rng)
    {
        // 7 segments: 0=top, 1=topRight, 2=botRight, 3=bot, 4=botLeft, 5=topLeft, 6=mid
        bool[][] map = new bool[][] {
            new bool[]{true,true,true,true,true,true,false},    // 0
            new bool[]{false,true,true,false,false,false,false},// 1
            new bool[]{true,true,false,true,true,false,true},   // 2
            new bool[]{true,true,true,true,false,false,true},   // 3
            new bool[]{false,true,true,false,false,true,true},  // 4
            new bool[]{true,false,true,true,false,true,true},   // 5
            new bool[]{true,false,true,true,true,true,true},    // 6
            new bool[]{true,true,true,false,false,false,false}, // 7
            new bool[]{true,true,true,true,true,true,true},     // 8
            new bool[]{true,true,true,true,false,true,true}     // 9
        };
        float t = w * 0.19f;
        float pad = t * 0.35f;
        float midY = y + h * 0.5f;

        Action<float, float, float, float, bool> drawSeg = (x1, y1, x2, y2, on) =>
        {
            if (!on)
            {
                using (Pen offPen = new Pen(Color.FromArgb(30, 220, 40, 40), t * 0.85f))
                {
                    offPen.StartCap = LineCap.Round; offPen.EndCap = LineCap.Round;
                    g.DrawLine(offPen, x1, y1, x2, y2);
                }
                return;
            }
            float j1 = (float)(rng.NextDouble() - 0.5) * 2.2f;
            float j2 = (float)(rng.NextDouble() - 0.5) * 2.2f;
            // Glow layers
            using (Pen glow1 = new Pen(Color.FromArgb(45, 255, 30, 30), t * 2.2f))
            using (Pen glow2 = new Pen(Color.FromArgb(90, 255, 45, 45), t * 1.45f))
            using (Pen core  = new Pen(Color.FromArgb(255, 235, 25, 25), t * 0.92f))
            using (Pen hot   = new Pen(Color.FromArgb(200, 255, 160, 140), t * 0.35f))
            using (Pen ink   = new Pen(Color.FromArgb(140, 90, 10, 10), 2.2f))
            {
                glow1.StartCap = glow1.EndCap = LineCap.Round;
                glow2.StartCap = glow2.EndCap = LineCap.Round;
                core.StartCap  = core.EndCap  = LineCap.Round;
                hot.StartCap   = hot.EndCap   = LineCap.Round;
                g.DrawLine(glow1, x1 + j1, y1 + j2, x2 - j1, y2 - j2);
                g.DrawLine(glow2, x1 + j1, y1 + j2, x2 - j1, y2 - j2);
                g.DrawLine(core,  x1 + j1, y1 + j2, x2 - j1, y2 - j2);
                g.DrawLine(hot,   x1, y1, x2, y2);
                // Sketchy hand-drawn ink edge hint
                g.DrawLine(ink, x1 + j1 - t*0.35f, y1 + j2, x2 - j1 - t*0.35f, y2 - j2);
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

    public static void DrawArabicPreview(string scene4aPath, string outPath)
    {
        using (Bitmap src0 = new Bitmap(scene4aPath))
        using (Bitmap src = NormalizeWhite(src0, 244))
        using (Bitmap canvas = new Bitmap(1080, 1920, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(canvas))
        {
            g.Clear(Color.White);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;

            // Fit 768x1376 -> 1080x1920 cleanly
            g.DrawImage(src, 0, 0, 1080, 1920);
            Random rng = new Random(42);

            // 1. Draw glowing red hand-drawn digital countdown timer in top white space (y = 32..340)
            RectangleF box = new RectangleF(135, 36, 810, 295);
            // Soft red glow halo behind timer
            for (int r = 6; r >= 1; r--)
            {
                using (Pen gp = new Pen(Color.FromArgb(14 * (7 - r), 255, 30, 30), r * 9f))
                {
                    gp.LineJoin = LineJoin.Round;
                    g.DrawRectangle(gp, box.X, box.Y, box.Width, box.Height);
                }
            }
            // White fill with tiny red tint
            using (SolidBrush bg = new SolidBrush(Color.FromArgb(245, 255, 246, 246)))
                g.FillRectangle(bg, box);

            // Sketchy double hand-drawn border
            using (Pen redSketch = new Pen(Color.FromArgb(230, 210, 20, 20), 7f))
            using (Pen blkSketch = new Pen(Color.FromArgb(220, 30, 20, 20), 4.5f))
            {
                redSketch.LineJoin = LineJoin.Round;
                blkSketch.LineJoin = LineJoin.Round;
                g.DrawRectangle(redSketch, box.X - 3, box.Y - 2, box.Width + 6, box.Height + 4);
                g.DrawRectangle(blkSketch, box.X + 4, box.Y + 4, box.Width - 8, box.Height - 8);
            }

            // Arabic title: "ميعاد التسليم"
            string deadlineText = "\u0645\u064A\u0639\u0627\u062F \u0627\u0644\u062A\u0633\u0644\u064A\u0645";
            using (Font fTitle = new Font("Simplified Arabic", 56f, FontStyle.Bold, GraphicsUnit.Pixel))
            using (StringFormat sf = new StringFormat(StringFormatFlags.DirectionRightToLeft))
            {
                sf.Alignment = StringAlignment.Center;
                sf.LineAlignment = StringAlignment.Center;
                RectangleF titleRect = new RectangleF(box.X, box.Y + 12, box.Width, 95);
                // Red glow behind Arabic text
                using (SolidBrush glowBr = new SolidBrush(Color.FromArgb(55, 255, 30, 30)))
                {
                    for (int ox = -4; ox <= 4; ox += 2)
                        for (int oy = -4; oy <= 4; oy += 2)
                            g.DrawString(deadlineText, fTitle, glowBr, new RectangleF(titleRect.X + ox, titleRect.Y + oy, titleRect.Width, titleRect.Height), sf);
                }
                // Dark sketchy offset outline
                using (SolidBrush darkBr = new SolidBrush(Color.FromArgb(220, 45, 10, 10)))
                    g.DrawString(deadlineText, fTitle, darkBr, new RectangleF(titleRect.X + 3, titleRect.Y + 3, titleRect.Width, titleRect.Height), sf);
                using (SolidBrush redBr = new SolidBrush(Color.FromArgb(255, 225, 18, 18)))
                    g.DrawString(deadlineText, fTitle, redBr, titleRect, sf);
            }

            // Hand-drawn glowing red digital countdown: 00:03
            float digW = 68f, digH = 122f, gap = 36f;
            float startX = 278f, digY = box.Y + 132f;
            DrawHandDrawnSevenSegDigit(g, 0, startX, digY, digW, digH, rng);
            DrawHandDrawnSevenSegDigit(g, 0, startX + digW + gap, digY, digW, digH, rng);
            // Colon dots
            float cx = startX + 2 * digW + gap + 46f;
            using (SolidBrush glowDot = new SolidBrush(Color.FromArgb(80, 255, 30, 30)))
            using (SolidBrush redDot = new SolidBrush(Color.FromArgb(255, 235, 20, 20)))
            {
                g.FillEllipse(glowDot, cx - 18, digY + 26, 36, 36);
                g.FillEllipse(glowDot, cx - 18, digY + 78, 36, 36);
                g.FillEllipse(redDot, cx - 10, digY + 34, 20, 20);
                g.FillEllipse(redDot, cx - 10, digY + 86, 20, 20);
            }
            float rx = cx + 44f;
            DrawHandDrawnSevenSegDigit(g, 0, rx, digY, digW, digH, rng);
            DrawHandDrawnSevenSegDigit(g, 3, rx + digW + gap, digY, digW, digH, rng);

            // 2. Draw hand-drawn speech bubble beside elderly donkey's shouting mouth: "اقروا الكود! اقروا الكود!"
            // In 1080x1920, elderly donkey mouth is around x=510, y=1490. Let's place bubble cleanly in the white space above/right of him around x=470..1020, y=1040..1245
            RectangleF bRect = new RectangleF(475, 1020, 545, 195);
            using (GraphicsPath bp = new GraphicsPath())
            {
                bp.AddEllipse(bRect);
                using (SolidBrush wb = new SolidBrush(Color.White))
                    g.FillPath(wb, bp);
                // Pointer tail toward elderly donkey mouth (x=520, y=1350)
                PointF[] tail = new PointF[] {
                    new PointF(615, 1200),
                    new PointF(515, 1345),
                    new PointF(680, 1205)
                };
                g.FillPolygon(Brushes.White, tail);
                using (Pen ink1 = new Pen(Color.Black, 6.5f))
                using (Pen ink2 = new Pen(Color.FromArgb(190, 25, 25, 25), 3.5f))
                {
                    ink1.LineJoin = LineJoin.Round;
                    g.DrawEllipse(ink1, bRect);
                    g.DrawEllipse(ink2, bRect.X - 4, bRect.Y + 3, bRect.Width + 6, bRect.Height - 4);
                    // Erase overlap line over tail base
                    using (Pen wp = new Pen(Color.White, 12f))
                        g.DrawLine(wp, 618, 1205, 676, 1208);
                    g.DrawLine(ink1, tail[0], tail[1]);
                    g.DrawLine(ink1, tail[1], tail[2]);
                }
            }
            string shoutText = "\u0627\u0642\u0631\u0648\u0627 \u0627\u0644\u0643\u0648\u062F!\n\u0627\u0642\u0631\u0648\u0627 \u0627\u0644\u0643\u0648\u062F!";
            using (Font fShout = new Font("Simplified Arabic", 52f, FontStyle.Bold, GraphicsUnit.Pixel))
            using (StringFormat sf = new StringFormat(StringFormatFlags.DirectionRightToLeft))
            {
                sf.Alignment = StringAlignment.Center;
                sf.LineAlignment = StringAlignment.Center;
                g.DrawString(shoutText, fShout, Brushes.Black, new RectangleF(bRect.X + 20, bRect.Y + 12, bRect.Width - 40, bRect.Height - 20), sf);
            }

            canvas.Save(outPath, ImageFormat.Png);
        }
    }
}
'@

Add-Type -TypeDefinition $csharp -ReferencedAssemblies System.Drawing
[ScenePrep]::BuildCleanScene3("$ws\assets\scene3_raw.jpg", "$ws\assets\asset_stone_ai.jpg", "$ws\scenes\scene3_prostrating.jpg")
[ScenePrep]::DrawArabicPreview("$ws\scenes\scene4a_elder_shouting.jpg", "$ws\build\preview_scene4_arabic.png")
Write-Output "Done preparing Scene 3 and Arabic overlay preview!"
