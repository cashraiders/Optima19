import UIKit

extension UIView {
    func sylvaxFirstSuperview<T: UIView>(matching type: T.Type) -> T? {
        if let view = self as? T {
            return view
        }
        return superview?.sylvaxFirstSuperview(matching: type)
    }
}
