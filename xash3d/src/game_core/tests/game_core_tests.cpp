#include "anonstrike/game_core.hpp"

#include <cassert>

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
    return 0;
}
