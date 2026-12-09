import SwiftUI
import UIKit

enum ForumFloatingRefreshVisibility {
    static func next(isVisible: Bool, previousOffset: CGFloat?, offset: CGFloat) -> Bool {
        guard let previousOffset else { return true }
        if offset <= 8 { return true }
        let delta = offset - previousOffset
        if delta > 6 { return false }
        if delta < -4 { return true }
        return isVisible
    }
}

enum ForumPullRefreshPolicy {
    static let triggerDistance: CGFloat = 52
    static let resetDistance: CGFloat = 6

    static func shouldTrigger(offset: CGFloat, isRefreshing: Bool, hasTriggered: Bool) -> Bool {
        !isRefreshing && !hasTriggered && offset <= -triggerDistance
    }

    static func shouldReset(offset: CGFloat) -> Bool {
        offset >= -resetDistance
    }
}

/// Native UIKit refresh control used by the forum feed.
struct ForumFloatingRefreshButton: UIViewRepresentable {
    var isLoading: Bool
    var action: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(action: action)
    }

    func makeUIView(context: Context) -> RefreshControlView {
        let control = RefreshControlView()
        control.translatesAutoresizingMaskIntoConstraints = false
        let button = control.button
        button.addAction(UIAction { [weak coordinator = context.coordinator] _ in
            coordinator?.action()
        }, for: .touchUpInside)
        button.accessibilityLabel = "刷新当前吧"
        button.accessibilityIdentifier = "forum.floatingRefresh"
        NSLayoutConstraint.activate([
            control.widthAnchor.constraint(equalToConstant: 52),
            control.heightAnchor.constraint(equalToConstant: 52)
        ])
        apply(isLoading: isLoading, to: control)
        return control
    }

    func updateUIView(_ control: RefreshControlView, context: Context) {
        context.coordinator.action = action
        apply(isLoading: isLoading, to: control)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: RefreshControlView, context: Context) -> CGSize? {
        CGSize(width: 52, height: 52)
    }

    private func apply(isLoading: Bool, to control: RefreshControlView) {
        var configuration: UIButton.Configuration
        if #available(iOS 26, *) {
            configuration = .plain()
            configuration.baseBackgroundColor = .clear
            configuration.background.backgroundColor = .clear
            control.effectView.effect = nil
            let effect = UIGlassEffect(style: .clear)
            effect.tintColor = UIColor.systemBlue.withAlphaComponent(0.30)
            effect.isInteractive = true
            control.effectView.effect = effect
        } else {
            configuration = .filled()
            configuration.baseBackgroundColor = .systemBlue
            control.effectView.effect = nil
        }
        configuration.baseForegroundColor = .white
        configuration.cornerStyle = .capsule
        configuration.showsActivityIndicator = isLoading
        configuration.image = UIImage(systemName: "arrow.clockwise",
                                      withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold))
        configuration.contentInsets = .zero
        control.button.configuration = configuration
        control.button.isEnabled = !isLoading
        control.layer.shadowColor = UIColor.black.cgColor
        control.layer.borderColor = UIColor.systemBlue.withAlphaComponent(0.24).cgColor
        if #available(iOS 26, *) {
            control.layer.borderWidth = 0.5
        } else {
            control.layer.borderWidth = 0
        }
        control.layer.cornerRadius = 26
        control.layer.shadowOpacity = 0.10
        control.layer.shadowRadius = 5
        control.layer.shadowOffset = CGSize(width: 0, height: 2)
    }

    final class Coordinator {
        var action: () -> Void

        init(action: @escaping () -> Void) {
            self.action = action
        }
    }
}

final class RefreshControlView: UIView {
    let effectView = UIVisualEffectView()
    let button = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        effectView.translatesAutoresizingMaskIntoConstraints = false
        effectView.isUserInteractionEnabled = false
        effectView.clipsToBounds = true
        effectView.layer.cornerRadius = 26
        effectView.layer.cornerCurve = .continuous
        addSubview(effectView)

        button.translatesAutoresizingMaskIntoConstraints = false
        addSubview(button)
        NSLayoutConstraint.activate([
            effectView.leadingAnchor.constraint(equalTo: leadingAnchor),
            effectView.trailingAnchor.constraint(equalTo: trailingAnchor),
            effectView.topAnchor.constraint(equalTo: topAnchor),
            effectView.bottomAnchor.constraint(equalTo: bottomAnchor),
            button.leadingAnchor.constraint(equalTo: leadingAnchor),
            button.trailingAnchor.constraint(equalTo: trailingAnchor),
            button.topAnchor.constraint(equalTo: topAnchor),
            button.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }
}
