#include "anonstrike/game_core.hpp"
#include "anonstrike/lobby.hpp"
#include "anonstrike/lobby_presentation.hpp"

#include <cassert>
#include <string>

using namespace anonstrike;

int main() {
    PlayerState player;
    resetPlayer(player, Team::Terrorist, ak47());
    assert(player.health == 100 && player.magazine == 30 && player.reserveAmmo == 90);
    for (int i = 0; i < 30; ++i) assert(consumeShot(player));
    assert(!canFire(player));
    assert(reload(player, ak47()));
    assert(player.magazine == 30 && player.reserveAmmo == 60);
    assert(applyDamage(player, 70));
    assert(player.health == 30 && player.alive);
    assert(applyDamage(player, 50));
    assert(!player.alive && player.health == 0);
    assert(!applyDamage(player, 20));

    RoundState round;
    beginRound(round, 5, 5);
    assert(round.phase == RoundPhase::Live && round.roundNumber == 1);
    round.terroristsAlive = 0;
    assert(evaluateRound(round) == RoundPhase::CounterTerroristsWon);
    beginRound(round, 3, 0);
    assert(evaluateRound(round) == RoundPhase::TerroristsWon);
    beginRound(round, 0, 0);
    assert(round.phase == RoundPhase::Draw);

    LobbyState lobby;
    assert(!createRoom(lobby, "12", "css_india_go", MatchMode::Competitive));
    assert(createRoom(lobby, "A7K9Q2", "css_india_go", MatchMode::Competitive));
    for (std::uint64_t id = 1; id <= 10; ++id) {
        const auto name = std::string("Player") + std::to_string(id);
        assert(joinRoom(lobby, id, name));
    }
    assert(!joinRoom(lobby, 11, "Player11"));
    assert(lobby.playerCount == 10);
    assert(teamCount(lobby, LobbyTeam::Terrorist) == 5);
    assert(teamCount(lobby, LobbyTeam::CounterTerrorist) == 5);
    assert(!canStartMatch(lobby));
    assert(!startMatch(lobby, 2));
    for (std::uint64_t id = 1; id <= 10; ++id)
        assert(setPlayerReady(lobby, id, true));
    assert(canStartMatch(lobby));
    assert(!startMatch(lobby, 2));
    assert(startMatch(lobby, 1));
    assert(!lobby.roomOpen);

    LobbyState second;
    assert(createRoom(second, "ROOM42", "css_india_go", MatchMode::TeamDeathmatch));
    assert(joinRoom(second, 100, "Host"));
    assert(joinRoom(second, 200, "Guest"));
    assert(leaveRoom(second, 100));
    assert(second.hostId == 200);
    assert(leaveRoom(second, 200));
    assert(!second.roomOpen && second.page == LobbyPage::Home);

    LobbyPresentation ui;
    initializeLobbyPresentation(ui);
    assert(ui.page == LobbyPage::Home);
    assert(ui.backgroundSceneId == "military_hangar");
    assert(kLobbyNavigation.size() == 5 && kLobbyModes.size() == 3);
    assert(activateLobbyPrimaryAction(ui) == LobbyUiAction::None);
    assert(!selectLobbyMode(ui, MatchMode::Competitive));
    assert(!selectLobbyMode(ui, MatchMode::TeamDeathmatch));
    assert(selectLobbyMode(ui, MatchMode::Practice));
    assert(activateLobbyPrimaryAction(ui) == LobbyUiAction::SelectPractice);
    assert(selectLobbyOperator(ui, OperatorId::Sas));
    assert(operatorModelPath(ui.selectedOperator) == "models/player/sas/sas.mdl");
    assert(selectLobbyWeapon(ui, WeaponId::Ak47));
    assert(weaponSourceAssetPath(ui.selectedWeapon) == "assets/imported_models/fps_ak_animated.glb");
    assert(weaponModelPath(ui.selectedWeapon).empty()); // GLB is not a GoldSrc runtime MDL.
    assert(selectLobbyNavigation(ui, LobbyNavigation::Inventory));
    assert(ui.page == LobbyPage::Inventory);
    assert(activateLobbyPrimaryAction(ui) == LobbyUiAction::OpenInventory);
    assert(selectLobbyNavigation(ui, LobbyNavigation::Settings));
    assert(activateLobbyPrimaryAction(ui) == LobbyUiAction::OpenSettings);
    return 0;
}
