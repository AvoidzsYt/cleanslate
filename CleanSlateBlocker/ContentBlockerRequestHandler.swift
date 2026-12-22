import UIKit
import MobileCoreServices
import UniformTypeIdentifiers

@objc(ContentBlockerRequestHandler)
final class ContentBlockerRequestHandler: NSObject, NSExtensionRequestHandling {
    func beginRequest(with context: NSExtensionContext) {
        guard let url = Bundle.main.url(forResource: "blockerRules", withExtension: "json") else {
            context.completeRequest(returningItems: [], completionHandler: nil)
            return
        }
        let attachment = NSItemProvider(contentsOf: url)!
        let item = NSExtensionItem()
        item.attachments = [attachment]
        context.completeRequest(returningItems: [item], completionHandler: nil)
    }
}
