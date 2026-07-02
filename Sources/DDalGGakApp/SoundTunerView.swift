import AVFoundation
import DDalGGakCore
import DDalGGakMac
import SwiftUI

struct SoundTunerView: View {
    @State private var selectedProfileID = "blue"
    @State private var layers: [TunerLayer] = []
    @State private var duration: Double = 0.12
    @State private var player: AVAudioEngineKeySoundPlayer?
    @State private var statusText = "Ready"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            Divider()
            profilePicker
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    durationSlider
                    ForEach(layers.indices, id: \.self) { index in
                        layerCard(index: index)
                    }
                }
                .padding(.vertical, 4)
            }
            Divider()
            footer
        }
        .padding(16)
        .frame(width: 420, height: 600)
        .onAppear { loadProfile(selectedProfileID) }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Sound Tuner")
                .font(.title2.bold())
            Spacer()
            Button("Play") { playCurrent() }
                .buttonStyle(.borderedProminent)
            Button("Copy Swift") { copySwiftCode() }
                .buttonStyle(.bordered)
        }
    }

    // MARK: - Profile Picker

    private var profilePicker: some View {
        Picker("Profile", selection: $selectedProfileID) {
            ForEach(SoundProfileCatalog.builtIn) { profile in
                Text(profile.displayName).tag(profile.id)
            }
        }
        .pickerStyle(.segmented)
        .onChange(of: selectedProfileID) { _, newID in loadProfile(newID) }
    }

    // MARK: - Duration

    private var durationSlider: some View {
        HStack {
            Text("Duration")
                .frame(width: 70, alignment: .leading)
            Slider(value: $duration, in: 0.02...0.3, step: 0.005)
            Text(String(format: "%.3fs", duration))
                .monospacedDigit()
                .frame(width: 50)
        }
    }

    // MARK: - Layer Card

    private func layerCard(index: Int) -> some View {
        let layer = layers[index]

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Layer \(index)")
                    .font(.headline)
                Spacer()
                Picker("", selection: $layers[index].waveType) {
                    Text("Sine").tag(WaveType.sine)
                    Text("Noise").tag(WaveType.noise)
                    Text("Click").tag(WaveType.clickTransient)
                }
                .pickerStyle(.segmented)
                .frame(width: 180)
                Button(role: .destructive) {
                    layers.remove(at: index)
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
            }

            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 4) {
                GridRow {
                    Text("Freq").frame(width: 45)
                    Slider(value: $layers[index].frequency, in: 20...8000, step: 10)
                    Text("\(Int(layers[index].frequency)) Hz")
                        .monospacedDigit()
                        .frame(width: 65)
                }
                GridRow {
                    Text("Amp").frame(width: 45)
                    Slider(value: $layers[index].amplitude, in: 0...1, step: 0.01)
                    Text(String(format: "%.2f", layers[index].amplitude))
                        .monospacedDigit()
                        .frame(width: 65)
                }
                GridRow {
                    Text("Decay").frame(width: 45)
                    Slider(value: $layers[index].decayExponent, in: 0.5...8, step: 0.1)
                    Text(String(format: "%.1f", layers[index].decayExponent))
                        .monospacedDigit()
                        .frame(width: 65)
                }
                GridRow {
                    Text("Delay").frame(width: 45)
                    Slider(value: $layers[index].delaySeconds, in: 0...0.2, step: 0.001)
                    Text(String(format: "%.3fs", layers[index].delaySeconds))
                        .monospacedDigit()
                        .frame(width: 65)
                }
                GridRow {
                    Text("Noise").frame(width: 45)
                    Slider(value: $layers[index].noiseAmount, in: 0...0.2, step: 0.001)
                    Text(String(format: "%.3f", layers[index].noiseAmount))
                        .monospacedDigit()
                        .frame(width: 65)
                }
            }
        }
        .padding(10)
        .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            Button("Add Layer") {
                layers.append(TunerLayer())
            }
            Spacer()
            Text(statusText)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Actions

    private func loadProfile(_ id: String) {
        guard let profile = SoundProfileCatalog.builtIn.first(where: { $0.id == id }) else { return }
        // Extract layers from profile via rendering and re-creating
        // For now, use hardcoded known layer configs
        switch id {
        case "blue":
            layers = [
                TunerLayer(frequency: 3200, amplitude: 0.7, decayExponent: 5.0, delaySeconds: 0, noiseAmount: 0.02, waveType: .clickTransient),
                TunerLayer(frequency: 350, amplitude: 0.5, decayExponent: 2.2, delaySeconds: 0, noiseAmount: 0.03, waveType: .sine),
                TunerLayer(frequency: 2800, amplitude: 0.4, decayExponent: 4.5, delaySeconds: 0.055, noiseAmount: 0.015, waveType: .clickTransient),
            ]
            duration = 0.12
        case "brown":
            layers = [
                TunerLayer(frequency: 420, amplitude: 0.55, decayExponent: 2.4, delaySeconds: 0, noiseAmount: 0.01, waveType: .sine),
                TunerLayer(frequency: 2800, amplitude: 0.15, decayExponent: 3.5, delaySeconds: 0, noiseAmount: 0.06, waveType: .noise),
                TunerLayer(frequency: 280, amplitude: 0.35, decayExponent: 2.8, delaySeconds: 0.008, noiseAmount: 0.005, waveType: .sine),
            ]
            duration = 0.07
        case "red":
            layers = [
                TunerLayer(frequency: 480, amplitude: 0.5, decayExponent: 3.2, delaySeconds: 0, noiseAmount: 0.005, waveType: .sine),
                TunerLayer(frequency: 650, amplitude: 0.25, decayExponent: 2.5, delaySeconds: 0, noiseAmount: 0.003, waveType: .sine),
                TunerLayer(frequency: 4200, amplitude: 0.08, decayExponent: 1.8, delaySeconds: 0.003, noiseAmount: 0, waveType: .sine),
            ]
            duration = 0.05
        case "thock":
            layers = [
                TunerLayer(frequency: 120, amplitude: 0.7, decayExponent: 1.4, delaySeconds: 0, noiseAmount: 0.003, waveType: .sine),
                TunerLayer(frequency: 75, amplitude: 0.35, decayExponent: 1.2, delaySeconds: 0, noiseAmount: 0, waveType: .sine),
                TunerLayer(frequency: 280, amplitude: 0.3, decayExponent: 2.0, delaySeconds: 0, noiseAmount: 0.005, waveType: .sine),
                TunerLayer(frequency: 1800, amplitude: 0.06, decayExponent: 2.5, delaySeconds: 0.005, noiseAmount: 0.04, waveType: .noise),
            ]
            duration = 0.14
        default:
            layers = [TunerLayer()]
            duration = 0.08
        }
    }

    private func playCurrent() {
        let soundLayers = layers.map { tl in
            SoundLayer(
                frequency: tl.frequency,
                amplitude: tl.amplitude,
                decayExponent: tl.decayExponent,
                delaySeconds: tl.delaySeconds,
                noiseAmount: tl.noiseAmount,
                waveType: tl.waveType
            )
        }
        let recipe = SoundRecipe(layers: soundLayers, duration: duration)
        let profile = SoundProfile(id: "tuned", displayName: "Tuned", summary: "", recipe: recipe)

        do {
            let p = try AVAudioEngineKeySoundPlayer(profiles: [profile])
            self.player = p
            p.play(profile: profile)
            statusText = "Playing"
        } catch {
            statusText = "Error: \(error.localizedDescription)"
        }
    }

    private func copySwiftCode() {
        var code = "SoundRecipe(\n    layers: [\n"
        for layer in layers {
            let wt: String
            switch layer.waveType {
            case .sine: wt = ".sine"
            case .noise: wt = ".noise"
            case .clickTransient: wt = ".clickTransient"
            }
            code += "        SoundLayer(\n"
            code += "            frequency: \(Int(layer.frequency)),\n"
            code += "            amplitude: \(String(format: "%.2f", layer.amplitude)),\n"
            code += "            decayExponent: \(String(format: "%.1f", layer.decayExponent)),\n"
            code += "            delaySeconds: \(String(format: "%.3f", layer.delaySeconds)),\n"
            code += "            noiseAmount: \(String(format: "%.3f", layer.noiseAmount)),\n"
            code += "            waveType: \(wt)\n"
            code += "        ),\n"
        }
        code += "    ],\n"
        code += "    duration: \(String(format: "%.3f", duration))\n"
        code += ")"

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code, forType: .string)
        statusText = "Copied to clipboard"
    }
}

// MARK: - TunerLayer (mutable copy of SoundLayer)

struct TunerLayer {
    var frequency: Double = 440
    var amplitude: Double = 0.5
    var decayExponent: Double = 2.0
    var delaySeconds: Double = 0
    var noiseAmount: Double = 0
    var waveType: WaveType = .sine
}
