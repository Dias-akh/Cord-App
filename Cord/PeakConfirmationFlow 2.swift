import SwiftUI
import PhotosUI

struct PeakConfirmationFlow: View {
    let confirmedPeak: ConqueredPeak
    var onDismiss: () -> Void

    @State private var hikeSession = HikeSession(peaks: [], totalDistance: 0, totalElevationGain: 0, totalDuration: 0)
    @State private var selectedBackground: UIImage?
    @State private var showImagePicker = false
    @State private var generatedImage: UIImage?
    @State private var showResultSheet = false

    private let accent = Color(red: 0.2, green: 0.8, blue: 0.5)

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 60))
                    .foregroundColor(accent)

                Text(L10n.t("peak.confirmedTitle"))
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                Text(confirmedPeak.name)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))

                VStack(spacing: 14) {
                    Button {
                        showImagePicker = true
                    } label: {
                        Label(L10n.t("peak.takePhoto"), systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(accent)

                    Button {
                        selectedBackground = nil
                        generateAndSave()
                    } label: {
                        Label(L10n.t("peak.defaultBackground"), systemImage: "sparkles")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.white)
                }
                .padding(.horizontal, 32)
                .padding(.top, 10)
            }
            .padding()
        }
        .sheet(isPresented: $showImagePicker) {
            SummitCameraPicker(selectedImage: $selectedBackground) {
                generateAndSave()
            }
        }
        .sheet(isPresented: $showResultSheet) {
            StoryResultSheet(image: generatedImage, onDismissAll: onDismiss)
        }
        .onAppear {
            
            let peaksToday = PeakStoryDataStore.shared.peaksInLast24Hours(from: confirmedPeak.reachedTimestamp)
            let tracker = HikeTrackingManager.shared
            hikeSession = HikeSession.build(
                from: peaksToday,
               
                distance: tracker.distanceMeters,
                elevationGain: max(peaksToday.reduce(0) { $0 + $1.elevation }, Int(tracker.elevationGainMeters)),
                duration: tracker.duration
            )
        }
    }

    private func generateAndSave() {
        let image: UIImage?

        if hikeSession.isMultiPeak {
            image = StoryRenderer.renderStoryImage {
                MultiPeakStoryView(peaks: hikeSession.peaks, stats: hikeSession, backgroundImage: selectedBackground)
            }
        } else {
            image = StoryRenderer.renderStoryImage {
                SinglePeakStoryView(peak: confirmedPeak, stats: hikeSession, backgroundImage: selectedBackground)
            }
        }

        guard let image else { return }
        generatedImage = image

        StorySharingManager.shared.saveGeneratedStory(
            image,
            isMultiPeak: hikeSession.isMultiPeak,
            alsoSaveToPhotos: true
        )
        

        HikeTrackingManager.shared.stopAndReset()

        showResultSheet = true
    }
}

// MARK: - Выбор фото с вершины

struct SummitCameraPicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    var onPicked: () -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: SummitCameraPicker
        init(_ parent: SummitCameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            picker.dismiss(animated: true)
            parent.selectedImage = info[.originalImage] as? UIImage
            parent.onPicked()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}
// MARK: Результат генерации

struct StoryResultSheet: View {
    let image: UIImage?
    var onDismissAll: () -> Void

    @ObservedObject private var sharingManager = StorySharingManager.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            if let image {
                ZStack(alignment: .top) {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(9.0 / 16.0, contentMode: .fit)
                        .cornerRadius(20)
                        .frame(maxHeight: 480)

                    if sharingManager.photoSaveState == .saved {
                        Label(L10n.t("story.savedToGallery"), systemImage: "checkmark.circle.fill")
                            .font(.caption.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color(red: 0.2, green: 0.8, blue: 0.5))
                            .cornerRadius(20)
                            .padding(.top, 14)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: sharingManager.photoSaveState)
                .padding(.top, 20)
            }

            if sharingManager.isNetworkAvailable {
                Button {
                    sharingManager.shareToInstagramStories()
                    dismiss()
                    onDismissAll()
                } label: {
                    Label(L10n.t("story.shareToInstagram"), systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.2, green: 0.8, blue: 0.5))
                .padding(.horizontal, 24)
            } else {
                Text(sharingManager.offlineSavedMessage)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 32)
            }

            Button(L10n.t("common.close")) {
                dismiss()
                onDismissAll()
            }
            .padding(.bottom, 20)
        }
    }
}
// MARK: Глобальный баннер "карточка готова к публикации"

struct StoryReadyBanner: View {
    @ObservedObject var sharingManager = StorySharingManager.shared

    var body: some View {
        if sharingManager.showReadyToShareBanner {
            VStack {
                HStack(spacing: 14) {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.t("story.bannerTitle"))
                            .font(.system(size: 15, weight: .bold))
                        Text(L10n.t("story.bannerSubtitle"))
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                }
                .padding(14)
                .background(.regularMaterial)
                .cornerRadius(16)
                .padding(.horizontal, 16)
                .onTapGesture {
                    sharingManager.shareToInstagramStories()
                }

                Spacer()
            }
            .padding(.top, 8)
            .transition(.move(edge: .top).combined(with: .opacity))
            .animation(.spring(), value: sharingManager.showReadyToShareBanner)
        }
    }
}
