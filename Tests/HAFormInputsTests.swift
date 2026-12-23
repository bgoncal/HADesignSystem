#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

struct HAFormInputsTests {
    @Test("A picker's items come under their headings, in the order the headings first come")
    func pickerSections() {
        let items = [
            HAPickerItem(id: "/map", primary: "Map", section: "Dashboards"),
            HAPickerItem(id: "/todo", primary: "To-do lists", section: "Other routes"),
            HAPickerItem(id: "/home", primary: "Overview", section: "Dashboards"),
            HAPickerItem(id: "/x", primary: "None"),
        ]
        let sections = HAPickerItem.sections(of: items)
        #expect(sections.map(\.title) == ["Dashboards", "Other routes", nil])
        #expect(sections.map { $0.items.map(\.id) } == [["/map", "/home"], ["/todo"], ["/x"]])
        #expect(HAPickerItem.sections(of: []).isEmpty)
        #expect(items[3] != HAPickerItem(id: "/x", primary: "None", section: "Dashboards"))
    }

    @Test func inputTypesAreTheFrontendsWords() {
        #expect(HAInputType.allCases.map(\.rawValue) == ["text", "search", "tel", "url", "email", "password", "number"])
        #expect(HAInputType(rawValue: "datetime-local") == nil)
    }

    @Test func onlyAPasswordIsHiddenAndOnlyTextKeepsItsCapitals() {
        #expect(HAInputType.allCases.filter(\.isSecure) == [.password])
        #expect(HAInputType.allCases.filter { !$0.keepsCase } == [.text])
        #expect(HAInputType.email.keyboardType == .emailAddress)
        #expect(HAInputType.url.textContentType == .URL)
    }

    @Test func numberModesAreTheFrontendsWords() {
        #expect(HANumberInputMode.allCases.map(\.rawValue) == ["box", "slider"])
    }

    @Test func aNumberIsTypedWithoutBothEnds() {
        let value = 5.0
        #expect(HANumberInput(label: "", value: .constant(value), mode: .slider, minimum: 0).isBox)
        #expect(!HANumberInput(label: "", value: .constant(value), mode: .slider, minimum: 0, maximum: 10).isBox)
        #expect(HANumberInput(label: "", value: .constant(value), mode: .box, minimum: 0, maximum: 10).isBox)
    }

    @Test func anyStepCutsTheRangeInAHundredAtLeast() {
        #expect(HANumberInput.sliderStep(minimum: 0, maximum: 100, step: nil) == 1)
        #expect(HANumberInput.sliderStep(minimum: 0, maximum: 10, step: nil) == 0.1)
        #expect(abs(HANumberInput.sliderStep(minimum: -2, maximum: 2, step: nil) - 0.01) < 1e-9)
        #expect(HANumberInput.sliderStep(minimum: 0, maximum: 10, step: 5) == 5)
    }

    @Test func aWholeNumberIsWrittenWithoutADecimalPoint() {
        #expect(HANumberInput.text(of: 30) == "30")
        #expect(HANumberInput.text(of: 0.5) == "0.5")
        #expect(HANumberInput.text(of: -2) == "-2")
    }

    @Test func aSearchFindsEveryWordAnywhereAndRanksTheNameFirst() {
        let items = [
            HAPickerItem(id: "light.desk", primary: "Desk lamp", secondary: "Kitchen office"),
            HAPickerItem(id: "light.kitchen", primary: "Kitchen", secondary: "Ceiling"),
            HAPickerItem(id: "switch.fan", primary: "Fan", searchTerms: ["Café"]),
        ]
        #expect(HAPickerItem.search(items, for: "kitchen").map(\.id) == ["light.kitchen", "light.desk"])
        #expect(HAPickerItem.search(items, for: "lamp desk").map(\.id) == ["light.desk"])
        #expect(HAPickerItem.search(items, for: "cafe").map(\.id) == ["switch.fan"])
        #expect(HAPickerItem.search(items, for: "  ").count == 3)
        #expect(HAPickerItem.search(items, for: "garage").isEmpty)
    }

    @Test func iconsAreNamedAsTheFrontendNamesThem() {
        #expect(HAIconPicker.name(of: .eyeOffIcon) == "mdi:eye-off")
        #expect(HAIconPicker.icon(named: "mdi:eye-off") == .eyeOffIcon)
        #expect(HAIconPicker.icon(named: "mdi:not-an-icon-at-all") == nil)
        #expect(HAIconPicker.icon(named: "hass:eye") == nil)
    }

    @Test func aColourIsWrittenAsHex() {
        #expect(HAColorInput.hex(of: [255, 160, 0]) == "#FFA000")
        #expect(HAColorInput.rgb(of: HAColorInput.color(of: [255, 160, 0])) == [255, 160, 0])
    }

    @Test func targetKindsAreTheFrontendsInItsOrder() {
        #expect(HATargetKind.allCases.map(\.rawValue) == ["floor", "area", "label", "device", "entity"])
        #expect(HATargetKind.device.targetKey == "device_id")
    }

    @Test func aRowMovesToWhereItWasDropped() {
        #expect(["a", "b", "c"].moving(from: 0, to: 2) == ["b", "c", "a"])
        #expect(["a", "b", "c"].moving(from: 2, to: 0) == ["c", "a", "b"])
        #expect(["a"].moving(from: 3, to: 0) == ["a"])
        #expect(HASortableRows<EmptyView>.source(of: "list/2", in: "list") == 2)
        #expect(HASortableRows<EmptyView>.source(of: "other/2", in: "list") == nil)
        #expect(HASortableRows<EmptyView>.source(of: nil, in: "list") == nil)
    }
}
#endif
