"""Point-level skill model.

Each player holds one latent skill for the whole tournament. A rally between players i and j
is won by i with probability `sigmoid(theta_i - theta_j)`, so equal skills give p = 1/2 and a
skill gap maps monotonically to a point-win probability.
"""

import numpy as np


def draw_skills(rng: np.random.Generator, n_players: int, spread: float) -> np.ndarray:
    """Draw one persistent logit-skill per player; `spread` is their standard deviation."""
    if n_players < 2:
        raise ValueError("need at least two players")
    if spread < 0.0:
        raise ValueError("spread must be non-negative")
    return rng.normal(0.0, spread, size=n_players)


def sigmoid(x: np.ndarray) -> np.ndarray:
    """Numerically stable logistic function."""
    out = np.empty_like(x, dtype=float)
    positive = x >= 0
    out[positive] = 1.0 / (1.0 + np.exp(-x[positive]))
    exp_x = np.exp(x[~positive])
    out[~positive] = exp_x / (1.0 + exp_x)
    return out


def point_win_probability(skills: np.ndarray, pairs: np.ndarray) -> np.ndarray:
    """Probability that the first player of each pair wins a rally."""
    gaps = skills[pairs[:, 0]] - skills[pairs[:, 1]]
    return sigmoid(gaps)
