#include "anonstrike/game_core.hpp"

#include <algorithm>

namespace anonstrike {

const WeaponDefinition& ak47() noexcept {
    static constexpr WeaponDefinition weapon{
        "ak47", 36, 30, 90, 0.10F, 2.45F
    };
    return weapon;
}

void resetPlayer(PlayerState& player, Team team, const WeaponDefinition& weapon) noexcept {
    player.team = team;
    player.health = 100;
    player.magazine = weapon.magazineSize;
    player.reserveAmmo = weapon.reserveAmmo;
    player.alive = true;
}

bool applyDamage(PlayerState& target, int damage) noexcept {
    if (!target.alive || damage <= 0) return false;
    target.health = std::max(0, target.health - damage);
    if (target.health == 0) target.alive = false;
    return true;
}

bool canFire(const PlayerState& player) noexcept {
    return player.alive && player.magazine > 0;
}

bool consumeShot(PlayerState& player) noexcept {
    if (!canFire(player)) return false;
    --player.magazine;
    return true;
}

bool reload(PlayerState& player, const WeaponDefinition& weapon) noexcept {
    if (!player.alive || player.magazine >= weapon.magazineSize || player.reserveAmmo <= 0)
        return false;
    const int needed = weapon.magazineSize - player.magazine;
    const int loaded = std::min(needed, player.reserveAmmo);
    player.magazine += loaded;
    player.reserveAmmo -= loaded;
    return loaded > 0;
}

void beginRound(RoundState& round, int terrorists, int counterTerrorists) noexcept {
    round.roundNumber += 1;
    round.terroristsAlive = std::max(0, terrorists);
    round.counterTerroristsAlive = std::max(0, counterTerrorists);
    round.phase = (round.terroristsAlive == 0 && round.counterTerroristsAlive == 0)
        ? RoundPhase::Draw : RoundPhase::Live;
}

RoundPhase evaluateRound(RoundState& round) noexcept {
    if (round.phase != RoundPhase::Live) return round.phase;
    if (round.terroristsAlive <= 0 && round.counterTerroristsAlive <= 0)
        round.phase = RoundPhase::Draw;
    else if (round.terroristsAlive <= 0)
        round.phase = RoundPhase::CounterTerroristsWon;
    else if (round.counterTerroristsAlive <= 0)
        round.phase = RoundPhase::TerroristsWon;
    return round.phase;
}

} // namespace anonstrike
