namespace DDalGGak.Core;

/// <summary>Per-keystroke pitch and level jitter, ported from PlaybackVariation.swift.</summary>
public readonly record struct PlaybackVariation(float Rate, float Gain)
{
    public const double MaxRateDeviation = 0.04;
    public const double MaxGainDeviation = 0.18;

    public static PlaybackVariation Neutral => new(1, 1);

    /// <param name="intensity">0 (uniform) … 1 (organic); clamped.</param>
    /// <param name="rateUnit">Uniform random value in -1…1; clamped.</param>
    /// <param name="gainUnit">Uniform random value in -1…1; clamped.</param>
    public static PlaybackVariation Make(double intensity, double rateUnit, double gainUnit)
    {
        intensity = Clamp(intensity, 0);
        var rate = 1 + MaxRateDeviation * intensity * Clamp(rateUnit, -1);
        var gain = 1 + MaxGainDeviation * intensity * Clamp(gainUnit, -1);
        return new PlaybackVariation((float)rate, (float)gain);
    }

    public static PlaybackVariation Random(double intensity, Random random) =>
        Make(intensity, random.NextDouble() * 2 - 1, random.NextDouble() * 2 - 1);

    private static double Clamp(double value, double lower) =>
        double.IsFinite(value) ? Math.Clamp(value, lower, 1) : 0;
}
