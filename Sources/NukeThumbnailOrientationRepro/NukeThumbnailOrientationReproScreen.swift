import ImageIO
import Nuke
import NukeUI
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

public struct NukeThumbnailOrientationReproScreen: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var pickedFile: PickedPhotoFile?
    @State private var isLoading = false

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                    Label("Pick Photo", systemImage: "photo.badge.plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                if let pickedFile {
                    metadataSection(for: pickedFile)

                    VStack(alignment: .leading, spacing: 16) {
                        NukePreviewCard(
                            title: "createThumbnailWithTransform = true",
                            url: pickedFile.url,
                            createThumbnailWithTransform: true
                        )

                        NukePreviewCard(
                            title: "createThumbnailWithTransform = false",
                            url: pickedFile.url,
                            createThumbnailWithTransform: false
                        )
                    }
                } else {
                    Text("Pick a photo to copy the original bytes into a temp file and compare Nuke thumbnail rendering with and without ImageIO transform.")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(20)
        }
        .overlay {
            if isLoading {
                ProgressView("Copying original bytes…")
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .task(id: selectedItem?.itemIdentifier) {
            guard let selectedItem else { return }
            await copySelectedPhoto(from: selectedItem)
        }
    }

    @ViewBuilder
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Nuke Thumbnail Orientation Repro")
                .font(.title2.weight(.bold))

            Text("This screen copies a picked photo as-is into a temp file, then displays it twice through Nuke thumbnailing.")
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func metadataSection(for file: PickedPhotoFile) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Copied File")
                .font(.headline)

            Text(file.url.path)
                .font(.footnote.monospaced())
                .textSelection(.enabled)

            Text("UTType: \(file.contentType)")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Text("Bytes: \(ByteCountFormatter.string(fromByteCount: Int64(file.byteCount), countStyle: .file))")
                .font(.footnote)
                .foregroundStyle(.secondary)

            if let orientation = file.orientation {
                Text("EXIF orientation: \(orientation)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                Text("EXIF orientation: unavailable")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @MainActor
    private func copySelectedPhoto(from item: PhotosPickerItem) async {
        isLoading = true
        defer { isLoading = false }

        guard let data = try? await item.loadTransferable(type: Data.self) else { return }

        let contentType = item.supportedContentTypes.first ?? .jpeg
        let fileExtension = contentType.preferredFilenameExtension ?? "jpg"
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(fileExtension)

        do {
            try data.write(to: url, options: .atomic)
            pickedFile = PickedPhotoFile(
                url: url,
                orientation: Self.readOrientation(from: data),
                byteCount: data.count,
                contentType: contentType.identifier
            )
        } catch {
            pickedFile = nil
        }
    }

    private static func readOrientation(from data: Data) -> UInt32? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else {
            return nil
        }
        return properties[kCGImagePropertyOrientation] as? UInt32
    }
}

private struct PickedPhotoFile {
    let url: URL
    let orientation: UInt32?
    let byteCount: Int
    let contentType: String
}

private struct NukePreviewCard: View {
    let title: String
    let url: URL
    let createThumbnailWithTransform: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)

            LazyImage(request: .reproThumbnail(url: url, createThumbnailWithTransform: createThumbnailWithTransform)) { state in
                if let image = state.image {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity)
                } else if let error = state.error {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Failed to load")
                            .font(.headline)
                        Text(error.localizedDescription)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 180, alignment: .leading)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 180)
                }
            }
            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

private extension ImageRequest {
    static func reproThumbnail(
        url: URL,
        createThumbnailWithTransform: Bool
    ) -> ImageRequest {
        var request = ImageRequest(url: url)
        var thumbnail = ImageRequest.ThumbnailOptions(maxPixelSize: 900)
        thumbnail.createThumbnailWithTransform = createThumbnailWithTransform
        request.thumbnail = thumbnail
        return request
    }
}

#Preview {
    NukeThumbnailOrientationReproScreen()
}
