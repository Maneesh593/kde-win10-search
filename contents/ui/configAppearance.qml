import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property alias cfg_barWidth: barWidth.value
    property alias cfg_barHeight: barHeight.value
    property alias cfg_cornerRadius: cornerRadius.value
    property alias cfg_sideMargin: sideMargin.value
    property alias cfg_borderWidth: borderWidth.value
    property alias cfg_fontSize: fontSize.value
    property alias cfg_popupWidth: popupWidth.value
    property alias cfg_popupMaxHeight: popupMaxHeight.value
    property alias cfg_popupRadius: popupRadius.value
    property alias cfg_resultLimit: resultLimit.value
    property alias cfg_backgroundOpacity: backgroundOpacity.value
    property alias cfg_popupOpacity: popupOpacity.value
    property alias cfg_useThemeColors: useThemeColors.checked
    property alias cfg_iconOnly: iconOnly.checked
    property alias cfg_showIcon: showIcon.checked
    property alias cfg_popupUseTheme: popupUseTheme.checked
    property alias cfg_reverseResults: reverseResults.checked
    property alias cfg_backgroundColor: backgroundColor.color
    property alias cfg_textColor: textColor.color
    property alias cfg_borderColor: borderColor.color
    property alias cfg_focusBorderColor: focusBorderColor.color
    property alias cfg_placeholderText: placeholderText.text

    function preset(background, opacity, ink, border) {
        useThemeColors.checked = false;
        backgroundColor.color = background;
        backgroundOpacity.value = opacity;
        textColor.color = ink;
        borderColor.color = border;
        focusBorderColor.color = "#0078d7";
        cornerRadius.value = 0;
        borderWidth.value = 1;
    }

    Kirigami.FormLayout {
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Presets")
        }
        RowLayout {
            QQC2.Button {
                text: i18n("Windows 10 light")
                onClicked: page.preset("#ffffff", 100, "#1f1f1f", "#8a8a8a")
            }
            QQC2.Button {
                text: i18n("Windows 10 dark")
                onClicked: page.preset("#ffffff", 12, "#ffffff", "#6b6b6b")
            }
            QQC2.Button {
                text: i18n("Plasma theme")
                onClicked: useThemeColors.checked = true
            }
        }
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Search box")
        }
        QQC2.SpinBox {
            id: barWidth
            Kirigami.FormData.label: i18n("Width (px):")
            from: 100; to: 2000
        }
        QQC2.SpinBox {
            id: barHeight
            Kirigami.FormData.label: i18n("Height (px):")
            from: 16; to: 200
        }
        QQC2.SpinBox {
            id: sideMargin
            Kirigami.FormData.label: i18n("Side margin (px):")
            from: 0; to: 100
        }
        QQC2.SpinBox {
            id: cornerRadius
            Kirigami.FormData.label: i18n("Corner radius (px):")
            from: 0; to: 100
        }
        QQC2.SpinBox {
            id: borderWidth
            Kirigami.FormData.label: i18n("Border width (px):")
            from: 0; to: 10
        }
        QQC2.SpinBox {
            id: fontSize
            Kirigami.FormData.label: i18n("Text size (px, 0 = auto):")
            from: 0; to: 48
        }
        QQC2.TextField {
            id: placeholderText
            Kirigami.FormData.label: i18n("Placeholder text:")
        }
        QQC2.CheckBox {
            id: iconOnly
            text: i18n("Icon only (expands when clicked)")
        }
        QQC2.CheckBox {
            id: showIcon
            enabled: !iconOnly.checked
            Kirigami.FormData.label: ""
            text: i18n("Show magnifier icon")
        }
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Colors")
        }
        QQC2.CheckBox {
            id: useThemeColors
            Kirigami.FormData.label: ""
            text: i18n("Follow the Plasma color scheme")
        }
        KQuickControls.ColorButton {
            id: backgroundColor
            Kirigami.FormData.label: i18n("Background:")
            enabled: !useThemeColors.checked
            showAlphaChannel: false
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Background opacity:")
            QQC2.Slider {
                id: backgroundOpacity
                from: 0; to: 100; stepSize: 1
            }
            QQC2.Label { text: Math.round(backgroundOpacity.value) + "%" }
        }
        KQuickControls.ColorButton {
            id: textColor
            Kirigami.FormData.label: i18n("Text and icon:")
            enabled: !useThemeColors.checked
            showAlphaChannel: false
        }
        KQuickControls.ColorButton {
            id: borderColor
            Kirigami.FormData.label: i18n("Border:")
            enabled: !useThemeColors.checked
            showAlphaChannel: false
        }
        KQuickControls.ColorButton {
            id: focusBorderColor
            Kirigami.FormData.label: i18n("Border when typing:")
            enabled: !useThemeColors.checked
            showAlphaChannel: false
        }
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Results popup")
        }
        QQC2.SpinBox {
            id: popupWidth
            Kirigami.FormData.label: i18n("Width (px):")
            from: 200; to: 1600
        }
        QQC2.SpinBox {
            id: popupMaxHeight
            Kirigami.FormData.label: i18n("Maximum height (px):")
            from: 150; to: 1600
        }
        QQC2.SpinBox {
            id: resultLimit
            Kirigami.FormData.label: i18n("Result limit:")
            from: 3; to: 50
        }
        QQC2.CheckBox {
            id: reverseResults
            Kirigami.FormData.label: ""
            text: i18n("Best match next to the box (bottom panel)")
        }
        QQC2.CheckBox {
            id: popupUseTheme
            Kirigami.FormData.label: ""
            text: i18n("Use the theme's popup background")
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Opacity:")
            enabled: !popupUseTheme.checked
            QQC2.Slider {
                id: popupOpacity
                from: 0; to: 100; stepSize: 1
            }
            QQC2.Label { text: Math.round(popupOpacity.value) + "%" }
        }
        QQC2.SpinBox {
            id: popupRadius
            Kirigami.FormData.label: i18n("Corner radius (px):")
            enabled: !popupUseTheme.checked
            from: 0; to: 40
        }
    }
}
