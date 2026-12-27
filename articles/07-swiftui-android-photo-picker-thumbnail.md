# Photo picker previews in SwiftUI and Android

A user wants to change a small album cover. The source could be a phone photo thousands of pixels wide. Decoding that entire file into a bitmap for a small preview wastes memory before a single pixel appears on screen.

A 4,000 by 3,000 image at four bytes per pixel takes about 46 MiB as an uncompressed buffer. That calculation excludes the compressed file, intermediate copies and framework overhead.

## SwiftUI and Image I/O

The iOS picker returns a selection item. The task loads the selected data and asks Image I/O for a thumbnail whose longest edge is at most 960 pixels. Applying the transform keeps orientation metadata in the decoding path.

```swift
nonisolated static func thumbnail(_ data: Data) async -> CGImage? {
    guard let src = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
    return CGImageSourceCreateThumbnailAtIndex(src,0,[
        kCGImageSourceCreateThumbnailFromImageAlways:true,
        kCGImageSourceCreateThumbnailWithTransform:true,
        kCGImageSourceThumbnailMaxPixelSize:960
    ] as CFDictionary)
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L256-L263)

This version still holds the encoded data in memory. For very large originals, consider a file-backed transfer. After awaiting the thumbnail, the study checks cancellation before replacing the preview. Otherwise a slow first selection could overwrite a newer choice.

## Android reads the bounds first

The Android picker hands the app a content URI. Reopen its stream after reading the dimensions. The first pass may already have consumed the bytes needed for decoding.

```kotlin
image=withContext(Dispatchers.IO) {
    val opts=BitmapFactory.Options().apply { inJustDecodeBounds=true }
    resolver.openInputStream(source)?.use { BitmapFactory.decodeStream(it,null,opts) }
    opts.inJustDecodeBounds=false
    while(maxOf(opts.outWidth,opts.outHeight)/opts.inSampleSize>1200) opts.inSampleSize*=2
    resolver.openInputStream(source)?.use { BitmapFactory.decodeStream(it,null,opts) }?.asImageBitmap()
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L144-L150)

The power-of-two sample factor trades a precise target size for a simple decode path. This small example does not normalize every EXIF orientation on Android. Include a rotated camera image in your tests before reusing the decoder.

## Keep the previous cover on cancel

Choose an image, open the picker a second time and cancel. The existing cover should remain. Then try a cloud-backed photo with a slow connection and switch to another one. Finally inspect allocations with a large file. The built-in sample button only changes the artwork and never opens the system library.

## Further reading

[Apple · bringing-photos-picker-to-your-swiftui-app](https://developer.apple.com/documentation/photokit/bringing-photos-picker-to-your-swiftui-app) · [Android · photopicker](https://developer.android.com/training/data-storage/shared/photopicker)

[Run study 07](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/swiftui-android-photo-picker-thumbnail/)

[SwiftUI project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/ios) · [Android project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/android)
