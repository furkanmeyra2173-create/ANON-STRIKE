#pragma once

#include "anonstrike/lobby.hpp"

#include <array>
#include <cstddef>
#include <cstdint>
#include <string_view>

namespace anonstrike {

enum class LobbyNavigation : std::uint8_t { Play, Inventory, Store, Missions, Settings };
enum class OperatorId : std::uint8_t { Terrorist, Gign, Gsg9, Sas, Urban };
enum class WeaponId : std::uint8_t { Ak47, DesertEagle, Knife };
enum class LobbyUiAction : std::uint8_t {
    None, OpenRoom, OpenInventory, OpenStore, OpenMissions, OpenSettings,
    SelectPractice, SelectTeamDeathmatch, SelectCompetitive
};

struct NavigationEntry {
    LobbyNavigation id;
    std::string_view label;
};

struct ModeEntry {
    MatchMode id;
    std::string_view label;
    std::string_view description;
    bool available;
};

struct OperatorPreview {
    OperatorId id;
    std::string_view displayName;
    std::string_view modelPath;
};

struct WeaponPreview {
    WeaponId id;
    std::string_view displayName;
    std::string_view sourceAssetPath;
    std::string_view runtimeModelPath;
};

struct LobbyPresentation {
    LobbyPage page{LobbyPage::Home};
    LobbyNavigation selectedNavigation{LobbyNavigation::Play};
    MatchMode selectedMode{MatchMode::Competitive};
    OperatorId selectedOperator{OperatorId::Terrorist};
    WeaponId selectedWeapon{WeaponId::Ak47};
    std::string_view backgroundSceneId{"military_hangar"};
    std::string_view playerName{"PLAYER"};
    int playerLevel{1};
    int credits{0};
    bool showOnlineStatus{false};
};

inline constexpr std::array<NavigationEntry, 5> kLobbyNavigation{{
    {LobbyNavigation::Play, "PLAY"},
    {LobbyNavigation::Inventory, "INVENTORY"},
    {LobbyNavigation::Store, "STORE"},
    {LobbyNavigation::Missions, "MISSIONS"},
    {LobbyNavigation::Settings, "SETTINGS"}
}};

inline constexpr std::array<ModeEntry, 3> kLobbyModes{{
    {MatchMode::Competitive, "COMPETITIVE", "5 VS 5 RANKED", false},
    {MatchMode::TeamDeathmatch, "TEAM DEATHMATCH", "5 VS 5", false},
    {MatchMode::Practice, "PRACTICE", "TRAINING", true}
}};

inline constexpr std::array<OperatorPreview, 5> kOperatorPreviews{{
    {OperatorId::Terrorist, "TERRORIST", "models/player/terror/terror.mdl"},
    {OperatorId::Gign, "GIGN", "models/player/gign/gign.mdl"},
    {OperatorId::Gsg9, "GSG9", "models/player/gsg9/gsg9.mdl"},
    {OperatorId::Sas, "SAS", "models/player/sas/sas.mdl"},
    {OperatorId::Urban, "URBAN", "models/player/urban/urban.mdl"}
}};

inline constexpr std::array<WeaponPreview, 3> kWeaponPreviews{{
    {WeaponId::Ak47, "AK-47", "assets/imported_models/fps_ak_animated.glb", ""},
    {WeaponId::DesertEagle, "DESERT EAGLE", "assets/imported_models/desert_eagle__first_person_animations.glb", ""},
    {WeaponId::Knife, "KNIFE", "assets/imported_models/knife_animated.glb", ""}
}};

void initializeLobbyPresentation(LobbyPresentation& presentation) noexcept;
bool selectLobbyNavigation(LobbyPresentation& presentation, LobbyNavigation item) noexcept;
bool selectLobbyMode(LobbyPresentation& presentation, MatchMode mode) noexcept;
bool selectLobbyOperator(LobbyPresentation& presentation, OperatorId operatorId) noexcept;
bool selectLobbyWeapon(LobbyPresentation& presentation, WeaponId weaponId) noexcept;
LobbyUiAction activateLobbyPrimaryAction(LobbyPresentation& presentation) noexcept;
std::string_view operatorModelPath(OperatorId operatorId) noexcept;
std::string_view weaponSourceAssetPath(WeaponId weaponId) noexcept;
std::string_view weaponModelPath(WeaponId weaponId) noexcept;

} // namespace anonstrike
