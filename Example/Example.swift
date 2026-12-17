//  Created by Fushanshui

import UIKit
import MKSwitch

@main
final class MKAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = MKSceneDelegate.self
        return configuration
    }
}

final class MKSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        let navigation = UINavigationController(rootViewController: MKDemoController())
        navigation.view.tintColor = .systemIndigo
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        self.window = window
    }
}


/// 垂直排列演示内容，窄屏和横屏下可滚动。
@MainActor
class MKGallery: UIViewController {
    let stack = UIStackView()
    let status = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        let guide = scroll.contentLayoutGuide
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -24),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -40)
        ])
        status.textColor = .secondaryLabel
        status.font = .preferredFont(forTextStyle: .subheadline)
        status.numberOfLines = 0
    }

    func section(_ text: String) {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .headline)
        stack.addArrangedSubview(label)
    }

    func row(_ views: [UIView], equal: Bool = true) {
        let line = UIStackView(arrangedSubviews: views)
        line.spacing = 12
        line.alignment = .center
        line.distribution = equal ? .fillEqually : .fill
        stack.addArrangedSubview(line)
    }

    func action(_ title: String, _ block: @escaping () -> Void) -> UIButton {
        var config = UIButton.Configuration.tinted()
        config.title = title
        config.cornerStyle = .medium
        config.buttonSize = .large
        return UIButton(configuration: config, primaryAction: UIAction { _ in block() })
    }
}

final class MKDemoController: MKGallery {
    private let master = MKSwitch(frame: .zero)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MKSwitch"
        section("外观与状态")
        add("消息通知", "bell.fill", .systemIndigo, true, control: master)
        let silent = add("静音模式", "speaker.slash.fill", .systemOrange, false)
        silent.tintColor = .systemOrange.withAlphaComponent(0.25)
        silent.thumbTintColor = .systemOrange
        silent.feedback = {}
        let thumb = add("夜间阅读", "moon.stars.fill", .systemPurple, true)
        thumb.thumbImage = UIImage(systemName: "moon.fill")?.withTintColor(.white, renderingMode: .alwaysOriginal)
        let image = add("渐变背景", "paintpalette.fill", .systemPink, true)
        image.onImage = track(.systemPink, .systemOrange)
        image.offImage = track(.systemGray3, .systemGray5)
        let large = add("自定义尺寸", "arrow.up.left.and.arrow.down.right", .systemTeal, true)
        large.widthAnchor.constraint(equalToConstant: 74).isActive = true
        large.heightAnchor.constraint(equalToConstant: 40).isActive = true
        add("不可操作", "lock.fill", .systemGray, false).isEnabled = false

        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "还原", primaryAction: UIAction { [weak self] _ in
            self?.master.setOn(true, animated: true)
            silent.setOn(false, animated: true)
            thumb.setOn(true, animated: true)
            image.setOn(true, animated: true)
            large.setOn(true, animated: true)
            self?.status.text = "已还原默认设置，没有发送 valueChanged。"
        })
        section("控制消息通知")
        row([action("动画切换") { [weak self] in self?.flip(true) },
             action("立即切换") { [weak self] in self?.flip(false) }])
        status.text = "点击或拖动开关，观察 valueChanged 回调。"
        stack.addArrangedSubview(status)
    }

    private func flip(_ animated: Bool) {
        master.setOn(!master.isOn, animated: animated)
        status.text = "代码设置为" + (master.isOn ? "开启" : "关闭") + "，不会发送 valueChanged。"
    }

    @discardableResult
    private func add(_ text: String, _ symbol: String, _ color: UIColor, _ on: Bool,
                     control: MKSwitch = MKSwitch(frame: .zero)) -> MKSwitch {
        control.accessibilityLabel = text
        control.onTintColor = color
        control.setOn(on, animated: false)
        control.addAction(UIAction { [weak self, weak control] _ in
            self?.status.text = text + (control?.isOn == true ? "已开启" : "已关闭") + "  ·  valueChanged"
        }, for: .valueChanged)
        let icon = UIImageView(image: UIImage(systemName: symbol))
        icon.tintColor = color
        icon.contentMode = .scaleAspectFit
        icon.widthAnchor.constraint(equalToConstant: 25).isActive = true
        let label = UILabel()
        label.text = text
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        control.setContentHuggingPriority(.required, for: .horizontal)
        let card = UIStackView(arrangedSubviews: [icon, label, control])
        card.spacing = 14
        card.alignment = .center
        card.isLayoutMarginsRelativeArrangement = true
        card.directionalLayoutMargins = .init(top: 15, leading: 18, bottom: 15, trailing: 18)
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 16
        stack.addArrangedSubview(card)
        return control
    }

    private func track(_ start: UIColor, _ end: UIColor) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 60, height: 32)).image { context in
            let colors = [start.cgColor, end.cgColor] as CFArray
            guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: nil) else { return }
            context.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 60, y: 32), options: [])
        }
    }
}
