#include "anonstrike/lobby_presentation.hpp"

namespace anonstrike {

void initializeLobbyPresentation(LobbyPresentation& presentation) noexcept {
    presentation = LobbyPresentation{};
}

bool selectLobbyNavigation(LobbyPresentation& presentation, LobbyNavigation item) noexcept {
    for (const auto& entry : kLobbyNavigation) {
        if (entry.id != item) continue;
        presentation.selectedNavigation = item;
        switch (item) {
            case LobbyNavigation::Play: presentation.page = LobbyPage::Home; break;
            case LobbyNavigation::Inventory: presentation.page = LobbyPage::Inventory; break;
            case LobbyNavigation::Store: presentation.page = LobbyPage::Store; break;
            case LobbyNavigation::Missions: presentation.page = LobbyPage::Missions; break;
            case LobbyNavigation::Settings: presentation.page = LobbyPage::Settings; break;
        }
        return true;
    }
    return false;
}

bool selectLobbyMode(LobbyPresentation& presentation, MatchMode mode) noexcept {
    for (const auto& entry : kLobbyModes) {
        if (entry.id != mode || !entry.available) continue;
        presentation.selectedMode = mode;
        return true;
    }
    return false;
}

bool selectLobbyOperator(LobbyPresentation& presentation, OperatorId operatorId) noexcept {
    for (const auto& entry : kOperatorPreviews) {
        if (entry.id != operatorId) continue;
        presentation.selectedOperator = operatorId;
        return true;
    }
    return false;
}

bool selectLobbyWeapon(LobbyPresentation& presentation, WeaponId weaponId) noexcept {
    for (const auto& entry : kWeaponPreviews) {
        if (entry.id != weaponId) continue;
        presentation.selectedWeapon = weaponId;
        return true;
    }
    return false;
}

LobbyUiAction activateLobbyPrimaryAction(LobbyPresentation& presentation) noexcept {
    if (presentation.selectedNavigation == LobbyNavigation::Play) {
        bool available = false;
        for (const auto& entry : kLobbyModes)
            if (entry.id == presentation.selectedMode) available = entry.available;
        if (!available) return LobbyUiAction::None;
    }
    switch (presentation.selectedNavigation) {
        case LobbyNavigation::Play:
            if (presentation.selectedMode == MatchMode::Practice) return LobbyUiAction::SelectPractice;
            if (presentation.selectedMode == MatchMode::TeamDeathmatch) return LobbyUiAction::SelectTeamDeathmatch;
            return LobbyUiAction::SelectCompetitive;
        case LobbyNavigation::Inventory: return LobbyUiAction::OpenInventory;
        case LobbyNavigation::Store: return LobbyUiAction::OpenStore;
        case LobbyNavigation::Missions: return LobbyUiAction::OpenMissions;
        case LobbyNavigation::Settings: return LobbyUiAction::OpenSettings;
    }
    return LobbyUiAction::None;
}

std::string_view weaponSourceAssetPath(WeaponId weaponId) noexcept {
    for (const auto& entry : kWeaponPreviews)
        if (entry.id == weaponId) return entry.sourceAssetPath;
    return {};
}

std::string_view operatorModelPath(OperatorId operatorId) noexcept {
    for (const auto& entry : kOperatorPreviews)
        if (entry.id == operatorId) return entry.modelPath;
    return {};
}

std::string_view weaponModelPath(WeaponId weaponId) noexcept {
    for (const auto& entry : kWeaponPreviews)
        if (entry.id == weaponId) return entry.runtimeModelPath;
    return {};
}

} // namespace anonstrike
