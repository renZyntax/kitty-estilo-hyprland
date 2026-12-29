"""Pone un kitty.fast_data_types falso: el de verdad solo existe dentro de kitty."""

import sys
from types import ModuleType
from typing import Any

fast_data_types: Any = ModuleType("kitty.fast_data_types")
fast_data_types.add_timer = lambda callback, interval, repeats: 0
fast_data_types.get_boss = lambda: None
sys.modules["kitty"] = ModuleType("kitty")
sys.modules["kitty.fast_data_types"] = fast_data_types
