import AppKit
import SwiftUI

struct CompanyLogo: View {
    let logoURL: URL?
    let ticker: String

    var body: some View {
        Group {
            if let image = CompanyLogos.image(at: logoURL) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding(2)
                    .background(.white, in: shape)
                    .overlay { shape.strokeBorder(Color.primary.opacity(0.12)) }
            } else {
                Text(String(ticker.prefix(2)))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.primary.opacity(0.08), in: shape)
            }
        }
        .frame(width: 30, height: 30)
        .accessibilityHidden(true)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 8)
    }
}

@MainActor
enum CompanyLogos {
    private static let cache = NSCache<NSURL, NSImage>()

    static func image(at url: URL?) -> NSImage? {
        guard let url else {
            return nil
        }
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }
        guard let image = NSImage(contentsOf: url) else {
            return nil
        }
        cache.setObject(image, forKey: url as NSURL)
        return image
    }
}
