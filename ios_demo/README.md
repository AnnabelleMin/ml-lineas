# LinEAS iOS Photos Demo (Local Style Transfer)

This folder contains a lightweight SwiftUI demo that mirrors the desired Photos-style UX:

- Pick an image from the device photo library.
- Use an **Intensity** slider (scaling bar) to control the effect strength.
- Select a style from a horizontal strip beneath the image.
- The output updates automatically (no manual "Generate" button).

The demo is intentionally local-only: it runs style transfer on-device via Core Image as a placeholder for a future Core ML model export of LinEAS.

## Quick start

1. Create a new iOS **App** project in Xcode (SwiftUI, iOS 16+).
2. Copy the files from `LineasPhotosDemo/` into the new Xcode project.
3. Ensure the app target includes the **PhotosUI** framework.
4. Run on a simulator or device.

## Next steps (model integration)

- Replace `StyleTransferEngine` with a Core ML pipeline once a LinEAS-to-Core ML export is available.
- Keep the interface unchanged so the same slider + style selection UI controls the on-device inference.
- Use an offline Core ML model bundle to preserve privacy (no cloud uploads).
