import HAIconicKit

/// What a target of an action can be, as the frontend's target picker offers them: a floor, an
/// area, a label, a device or an entity, in the order it lists them.
public enum HATargetKind: String, CaseIterable, Sendable {
    case floor
    case area
    case label
    case device
    case entity

    /// The key a target holds this kind under: `floor_id`, `area_id`, `label_id`, `device_id`,
    /// `entity_id`.
    public var targetKey: String {
        "\(rawValue)_id"
    }

    /// The icon the frontend gives a chip of this kind when the thing has none of its own.
    public var icon: MaterialDesignIcons {
        switch self {
        case .floor: .homeFloorAIcon
        case .area: .textureBoxIcon
        case .label: .labelIcon
        case .device: .devicesIcon
        case .entity: .shapeIcon
        }
    }
}
