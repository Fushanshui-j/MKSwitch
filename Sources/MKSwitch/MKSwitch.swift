//
//  MKSwitch.swift
//  MKSwitch
//
//  Created by Fushanshui on 2025/9/9.
//

import UIKit


/// 模仿 `UISwitch` 外观、状态 API 和交互方式的自定义开关控件。
///
/// 控件支持开关状态背景颜色或图像、滑块颜色或图像，并通过 Auto Layout
/// 或 frame 接收自定义尺寸；未指定尺寸时使用与 `UISwitch` 一致的固有尺寸。
@IBDesignable
public class MKSwitch: UIControl {

    /// 用户切换状态后的触觉反馈。传入空闭包可禁用。
    public var feedback: @MainActor () -> Void = {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    // MARK: - Public Properties

    /// 开启状态的背景色；设置 `onImage` 后该颜色不参与显示。
    public var onTintColor: UIColor? = .systemBlue {
        didSet { updateBackground() }
    }

    /// 关闭状态的背景色；设置 `offImage` 后该颜色不参与显示。
    public override var tintColor: UIColor! {
        didSet { updateBackground() }
    }

    /// 开启状态的背景图像；非空时优先于 `onTintColor`。
    public var onImage: UIImage? {
        didSet { updateBackground() }
    }

    /// 关闭状态的背景图像；非空时优先于 `tintColor`。
    public var offImage: UIImage? {
        didSet { updateBackground() }
    }

    /// 滑块颜色；设置 `thumbImage` 后该颜色不参与显示。
    public var thumbTintColor: UIColor? = .white {
        didSet { updateThumb() }
    }

    /// 滑块图像；非空时优先于 `thumbTintColor`。
    public var thumbImage: UIImage? {
        didSet { updateThumb() }
    }

    /// 当前是否处于开启状态；直接赋值只更新状态和外观，不发送 `.valueChanged`。
    public var isOn: Bool {
        get { _isOn }
        set { setOn(newValue, animated: false) }
    }

    /// 禁用时阻止触摸和辅助功能切换，并使用接近系统开关的弱化外观。
    public override var isEnabled: Bool {
        didSet {
            updateEnabledAppearance()
            if !isEnabled {
                restoreTrackingState(animated: false)
            }
        }
    }

    // MARK: - Private Properties

    /// 内部保存的开关状态，程序赋值和用户交互最终都提交到这里。
    private var _isOn = false

    /// 承载背景和滑块的内部容器，尺寸始终与控件边界一致。
    private let contentView = UIView()
    /// 根据开关状态显示背景颜色或背景图像。
    private let backgroundImageView = UIImageView()
    /// 显示圆形滑块颜色或自定义滑块图像。
    private let thumbImageView = UIImageView()

    /// 控制滑块边长的约束，尺寸变化时会限制在控件边界以内。
    private var thumbHeightConstraint: NSLayoutConstraint!
    /// 控制滑块横向位置的物理左侧约束，支持拖动过程连续更新。
    private var thumbLeftConstraint: NSLayoutConstraint!

    /// 滑块与开关背景边缘之间的标准间距。
    private let thumbPadding: CGFloat = 2
    /// 超过该位移后，将一次触摸识别为拖动而不是点击。
    private let dragActivationDistance: CGFloat = 2
    /// 状态切换动画和背景淡入淡出的统一时长。
    private let animationDuration: TimeInterval = 0.2

    /// 本次触摸开始时已经提交的开关状态，用于取消时恢复。
    private var trackingInitialIsOn = false
    /// 本次触摸开始位置的横坐标。
    private var trackingStartTouchX: CGFloat = 0
    /// 本次触摸开始时滑块左侧位置。
    private var trackingStartThumbOriginX: CGFloat = 0
    /// 拖动过程中用于预览背景的临时状态，不直接修改公开的 `isOn`。
    private var trackingPreviewIsOn: Bool?
    /// 当前触摸是否已经超过拖动阈值。
    private var isDraggingThumb = false

    /// 绘制背景时使用拖动预览状态，非拖动阶段使用已提交状态。
    private var displayedIsOn: Bool {
        trackingPreviewIsOn ?? isOn
    }

    /// 当前尺寸下允许滑块使用的安全边长。
    private var thumbSideLength: CGFloat {
        max(0, min(bounds.width, bounds.height) - thumbPadding * 2)
    }

    /// 滑块能够到达的最左侧位置。
    private var minimumThumbOriginX: CGFloat {
        min(thumbPadding, max(0, (bounds.width - thumbSideLength) / 2))
    }

    /// 滑块能够到达的最右侧位置。
    private var maximumThumbOriginX: CGFloat {
        max(minimumThumbOriginX, bounds.width - minimumThumbOriginX - thumbSideLength)
    }

    /// 当前界面布局方向是否为从右向左。
    private var mk_isRightToLeft: Bool {
        effectiveUserInterfaceLayoutDirection == .rightToLeft
    }

    // MARK: - Initialization

    /// 通过代码创建控件并执行统一初始化。
    public override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    /// 支持从 Storyboard 或 XIB 解码，并执行与代码初始化一致的配置。
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    /// 设置默认样式、视图层级、约束、可访问性和初始关闭状态。
    private func commonInit() {
        tintColor = .lightGray
        isAccessibilityElement = true
        accessibilityTraits.insert(.button)
        setupUI()
        setupConstraints()
        updateAppearance(animated: false)
        updateThumb()
        updateEnabledAppearance()
        updateAccessibilityState()
    }

    // MARK: - UI Setup

    /// 创建背景和滑块视图；触摸由 `UIControl` 的 tracking 方法统一处理。
    private func setupUI() {
        contentView.backgroundColor = .clear
        contentView.isUserInteractionEnabled = false
        addSubview(contentView)

        backgroundImageView.contentMode = .scaleToFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.isUserInteractionEnabled = false
        contentView.addSubview(backgroundImageView)

        thumbImageView.contentMode = .center
        thumbImageView.clipsToBounds = true
        thumbImageView.isUserInteractionEnabled = false
        contentView.addSubview(thumbImageView)
    }

    /// 建立容器、背景和滑块约束，滑块尺寸与位置会在布局阶段更新。
    private func setupConstraints() {
        contentView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        thumbImageView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentView.topAnchor.constraint(equalTo: topAnchor),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor),

            backgroundImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            backgroundImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            thumbImageView.widthAnchor.constraint(equalTo: thumbImageView.heightAnchor),
            thumbImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])

        thumbHeightConstraint = thumbImageView.heightAnchor.constraint(equalToConstant: 0)
        thumbLeftConstraint = thumbImageView.leftAnchor.constraint(equalTo: contentView.leftAnchor)
        NSLayoutConstraint.activate([thumbHeightConstraint, thumbLeftConstraint])
    }

    // MARK: - State Updates

    /// 设置开关状态，可选择是否播放动画。
    ///
    /// 与 `UISwitch` 一致，程序调用该方法只更新状态，不发送 `.valueChanged`；
    /// `.valueChanged` 仅由触摸或辅助功能操作引起的真实状态变化发送。
    /// - Parameters:
    ///   - on: 新的开关状态。
    ///   - animated: 是否播放背景和滑块切换动画。
    public func setOn(_ on: Bool, animated: Bool) {
        clearTrackingState()
        _ = applyState(on, animated: animated)
    }

    /// 提交状态并刷新外观及辅助功能，返回状态是否实际发生变化。
    @discardableResult
    private func applyState(_ on: Bool, animated: Bool) -> Bool {
        let didChange = _isOn != on
        _isOn = on
        updateAppearance(animated: animated)
        updateAccessibilityState()
        return didChange
    }

    /// 提交用户引起的状态变化，并在确实变化时发送触感和 `.valueChanged`。
    private func commitUserState(_ on: Bool) {
        clearTrackingState()
        guard applyState(on, animated: true) else { return }
        feedback()
        sendActions(for: .valueChanged)
    }

    /// 清理一次触摸留下的临时状态，不主动刷新外观。
    private func clearTrackingState() {
        trackingPreviewIsOn = nil
        isDraggingThumb = false
        isHighlighted = false
    }

    /// 取消当前触摸并恢复到触摸开始前已经提交的状态和位置。
    private func restoreTrackingState(animated: Bool) {
        clearTrackingState()
        updateAppearance(animated: animated)
        updateAccessibilityState()
    }

    // MARK: - Appearance Updates

    /// 同步刷新背景和滑块位置，可选择是否播放状态切换动画。
    private func updateAppearance(animated: Bool) {
        updateBackground(animated: animated)
        updateThumbPosition(animated: animated)
    }

    /// 根据当前提交或拖动预览状态选择背景图像、背景颜色和过渡方式。
    private func updateBackground(animated: Bool = false) {
        let updateBlock = {
            if self.displayedIsOn {
                if let onImage = self.onImage {
                    self.backgroundImageView.image = onImage
                    self.backgroundImageView.backgroundColor = .clear
                } else {
                    self.backgroundImageView.image = nil
                    self.backgroundImageView.backgroundColor = self.onTintColor ?? .systemBlue
                }
            } else if let offImage = self.offImage {
                self.backgroundImageView.image = offImage
                self.backgroundImageView.backgroundColor = .clear
            } else {
                self.backgroundImageView.image = nil
                self.backgroundImageView.backgroundColor = self.tintColor
            }
        }

        if animated {
            UIView.transition(
                with: backgroundImageView,
                duration: animationDuration,
                options: [.transitionCrossDissolve, .beginFromCurrentState],
                animations: updateBlock
            )
        } else {
            updateBlock()
        }
    }

    /// 将滑块移动到当前提交状态对应的端点，并按需执行位移动画。
    private func updateThumbPosition(animated: Bool) {
        guard let thumbLeftConstraint else { return }
        contentView.layoutIfNeeded()
        thumbLeftConstraint.constant = thumbOriginX(for: isOn)

        let updateBlock = {
            self.contentView.layoutIfNeeded()
        }
        if animated {
            UIView.animate(
                withDuration: animationDuration,
                delay: 0,
                options: [.curveEaseInOut, .beginFromCurrentState],
                animations: updateBlock
            )
        } else {
            updateBlock()
        }
    }

    /// 根据自定义图像或颜色刷新滑块内容和阴影。
    private func updateThumb() {
        if let thumbImage {
            thumbImageView.image = thumbImage
            thumbImageView.backgroundColor = .clear
        } else {
            thumbImageView.image = nil
            thumbImageView.backgroundColor = thumbTintColor
        }

        thumbImageView.layer.shadowColor = UIColor.black.cgColor
        thumbImageView.layer.shadowOffset = CGSize(width: 0, height: 1)
        thumbImageView.layer.shadowRadius = 1.5
        thumbImageView.layer.shadowOpacity = 0.3
    }

    /// 根据可用性弱化或恢复内部内容，不覆盖调用方设置给控件自身的透明度。
    private func updateEnabledAppearance() {
        contentView.alpha = isEnabled ? 1 : 0.5
    }

    /// 根据开关状态更新 VoiceOver 读取的当前值。
    private func updateAccessibilityState() {
        accessibilityValue = isOn ? "On" : "Off"
    }

    // MARK: - Touch Tracking

    /// 记录触摸起点和当前滑块位置，为点击或连续拖动做准备。
    public override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        guard isEnabled else { return false }
        contentView.layoutIfNeeded()
        trackingInitialIsOn = isOn
        trackingStartTouchX = touch.location(in: self).x
        trackingStartThumbOriginX = thumbImageView.frame.minX
        trackingPreviewIsOn = isOn
        isDraggingThumb = false
        isHighlighted = true
        return true
    }

    /// 跟随手指连续移动滑块，并在越过中点时预览对应的背景状态。
    public override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        guard isEnabled, trackingPreviewIsOn != nil else {
            restoreTrackingState(animated: true)
            return false
        }

        let touchX = touch.location(in: self).x
        let translationX = touchX - trackingStartTouchX
        if abs(translationX) >= dragActivationDistance {
            isDraggingThumb = true
        }
        guard isDraggingThumb else { return true }

        updateTrackingPosition(translationX: translationX)
        return true
    }

    /// 结束触摸：点击时反转状态，拖动时提交滑块所在半区对应的状态。
    public override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        defer { super.endTracking(touch, with: event) }
        guard isEnabled, trackingPreviewIsOn != nil, let touch else {
            restoreTrackingState(animated: true)
            return
        }

        let location = touch.location(in: self)
        guard point(inside: location, with: event) else {
            restoreTrackingState(animated: true)
            return
        }

        if isDraggingThumb {
            updateTrackingPosition(translationX: location.x - trackingStartTouchX)
        }
        let targetIsOn = isDraggingThumb
            ? (trackingPreviewIsOn ?? trackingInitialIsOn)
            : !trackingInitialIsOn
        commitUserState(targetIsOn)
    }

    /// 系统取消触摸时恢复原状态，不发送 `.valueChanged`。
    public override func cancelTracking(with event: UIEvent?) {
        super.cancelTracking(with: event)
        restoreTrackingState(animated: true)
    }

    /// 根据触摸位移更新滑块约束和拖动过程的临时状态。
    private func updateTrackingPosition(translationX: CGFloat) {
        let proposedOriginX = trackingStartThumbOriginX + translationX
        let boundedOriginX = min(maximumThumbOriginX, max(minimumThumbOriginX, proposedOriginX))
        thumbLeftConstraint.constant = boundedOriginX
        contentView.layoutIfNeeded()

        let previewIsOn = isOn(forThumbOriginX: boundedOriginX)
        guard trackingPreviewIsOn != previewIsOn else { return }
        trackingPreviewIsOn = previewIsOn
        updateBackground()
    }

    /// 返回指定状态在当前布局方向下对应的滑块端点。
    private func thumbOriginX(for isOn: Bool) -> CGFloat {
        let usesMaximumOrigin = mk_isRightToLeft ? !isOn : isOn
        return usesMaximumOrigin ? maximumThumbOriginX : minimumThumbOriginX
    }

    /// 根据滑块横向位置判断拖动结束后应提交的状态。
    private func isOn(forThumbOriginX originX: CGFloat) -> Bool {
        let travelDistance = maximumThumbOriginX - minimumThumbOriginX
        guard travelDistance > 0 else { return trackingInitialIsOn }
        let progress = (originX - minimumThumbOriginX) / travelDistance
        return mk_isRightToLeft ? progress < 0.5 : progress >= 0.5
    }

    // MARK: - Accessibility

    /// VoiceOver 双击时执行与普通点击相同的用户状态切换。
    public override func accessibilityActivate() -> Bool {
        guard isEnabled else { return false }
        commitUserState(!isOn)
        return true
    }

    // MARK: - Layout

    /// 尺寸变化后更新胶囊圆角、滑块安全边长和当前状态位置。
    public override func layoutSubviews() {
        super.layoutSubviews()

        let backgroundCornerRadius = min(bounds.width, bounds.height) / 2
        backgroundImageView.layer.cornerRadius = backgroundCornerRadius
        backgroundImageView.layer.masksToBounds = true

        thumbHeightConstraint.constant = thumbSideLength
        thumbImageView.layer.cornerRadius = thumbSideLength / 2
        if !isDraggingThumb {
            thumbLeftConstraint.constant = thumbOriginX(for: isOn)
        }
        contentView.layoutIfNeeded()
    }

    // MARK: - Intrinsic Content Size

    /// 未提供外部尺寸约束时，返回系统 `UISwitch` 的默认尺寸。
    public override var intrinsicContentSize: CGSize {
        CGSize(width: 51, height: 31)
    }
}
