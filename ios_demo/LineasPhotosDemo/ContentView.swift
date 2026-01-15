import PhotosUI
import SwiftUI

struct ContentView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var inputImage: UIImage?
    @State private var outputImage: UIImage?
    @State private var intensity: Double = 0.6
    @State private var selectedStyle: StyleOption = .dreamy
    @State private var isProcessing = false

    private let engine = StyleTransferEngine()

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.secondarySystemBackground))
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(alignment: .center) {
                            if let outputImage {
                                Image(uiImage: outputImage)
                                    .resizable()
                                    .scaledToFill()
                                    .clipped()
                            } else {
                                VStack(spacing: 12) {
                                    Image(systemName: "photo.on.rectangle")
                                        .font(.system(size: 40))
                                        .foregroundColor(.secondary)
                                    Text("Select a photo to begin")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .overlay(alignment: .topTrailing) {
                            if isProcessing {
                                ProgressView()
                                    .padding(12)
                            }
                        }
                }
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Intensity")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.0f%%", intensity * 100))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Slider(value: $intensity, in: 0...1)
                        .onChange(of: intensity) { _, _ in
                            applyStyle()
                        }
                }
                .padding(.horizontal)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(StyleOption.allCases) { option in
                            StyleChip(option: option, isSelected: option == selectedStyle)
                                .onTapGesture {
                                    selectedStyle = option
                                    applyStyle()
                                }
                        }
                    }
                    .padding(.horizontal)
                }

                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label("Choose Photo", systemImage: "photo")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.accentColor.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
            .navigationTitle("LinEAS Styles")
        }
        .onChange(of: selectedItem) { _, newItem in
            guard let newItem else { return }
            Task {
                await loadImage(from: newItem)
            }
        }
    }

    @MainActor
    private func loadImage(from item: PhotosPickerItem) async {
        if let data = try? await item.loadTransferable(type: Data.self),
           let image = UIImage(data: data) {
            inputImage = image
            applyStyle()
        }
    }

    private func applyStyle() {
        guard let inputImage else { return }
        isProcessing = true
        let currentStyle = selectedStyle
        let currentIntensity = intensity
        Task.detached(priority: .userInitiated) {
            let styled = engine.applyStyle(to: inputImage, style: currentStyle, intensity: currentIntensity)
            await MainActor.run {
                outputImage = styled ?? inputImage
                isProcessing = false
            }
        }
    }
}

private struct StyleChip: View {
    let option: StyleOption
    let isSelected: Bool

    var body: some View {
        Text(option.displayName)
            .font(.subheadline)
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
            .foregroundColor(isSelected ? .white : .primary)
            .clipShape(Capsule())
    }
}

#Preview {
    ContentView()
}
