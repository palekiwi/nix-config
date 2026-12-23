require("globals")

-- Tag configurations organized by screen role instead of numeric index
-- This makes tag assignment predictable regardless of screen detection order

-- Single screen configuration (fallback)
local single = {
  primary = {
    {
      name = TAGS[1],
      key = "r",
      layout = LAYOUT_MAX,
      master_width_factor = 0.5,
      master_fill_policy = "master_width_factor",
      master_count = 1,
      gap = 0,
    },
    {
      name = TAGS[2],
      key = "s",
      column_count = 1,
      gap_single_client = true,
      layout = LAYOUT_MAX,
      master_fill_policy = "master_width_factor",
      master_width_factor = 0.5,
    },
    {
      name = TAGS[3],
      key = "t",
      column_count = 1,
      gap_single_client = true,
      layout = LAYOUT_MAX,
      master_fill_policy = "master_width_factor",
      master_width_factor = 0.5,
      selected = true,
    },
    {
      name = TAGS[4],
      key = "x",
      layout = LAYOUT_MAX,
      master_width_factor = 0.5,
    },
    {
      name = TAGS[5],
      key = "c",
      layout = LAYOUT_MAX,
      master_width_factor = 0.5,
    },
    {
      name = TAGS[6],
      key = "d",
      layout = LAYOUT_MAX,
      master_width_factor = 0.5,
    },
    {
      name = TAGS[7],
      key = "w",
      layout = LAYOUT_MAX,
      master_width_factor = 0.5,
    },
    {
      name = TAGS[8],
      key = "f",
      layout = LAYOUT_MAX,
      master_width_factor = 0.7,
    },
    {
      name = TAGS[9],
      key = "p",
      layout = LAYOUT_MAX,
      master_width_factor = 0.5,
      gap = 0,
    },
    {
      name = TAGS[10],
      key = "a",
      layout = LAYOUT_MAX,
      master_width_factor = 0.66,
      gap = 0,
    },
    {
      name = TAGS[11],
      key = "b",
      layout = LAYOUT_MAX,
      master_width_factor = 0.5,
    },
    {
      name = TAGS[12],
      key = "g",
      layout = LAYOUT_MAX,
      master_width_factor = 0.5,
      selected = true,
    },
    {
      name = TAGS[13],
      key = "v",
      layout = LAYOUT_MAX,
      master_width_factor = 0.5,
    },
  }
}

-- Split ultrawide: two virtual screens from one physical monitor.
-- Keys follow Colemak finger columns, so the same finger addresses the
-- same slot on both screens (w|r, f|s, p|t, b|g, a|z).
local ultrawide_left = {
  {
    name = TAGS[7],
    key = "w",
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
  },
  {
    name = TAGS[8],
    key = "f",
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
  },
  {
    name = TAGS[9],
    key = "p",
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
    gap = 0,
  },
  {
    name = TAGS[11],
    key = "b",
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
  },
  {
    name = TAGS[10],
    key = "a",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
    gap = 0,
    selected = true,
  },
  {
    name = TAGS[12],
    key = "z",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
    gap = 0,
  }
}

local ultrawide_right = {
  {
    name = TAGS[1],
    key = "r",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
    master_fill_policy = "expand",
    master_count = 1,
    gap = 0,
  },
  {
    name = TAGS[2],
    key = "s",
    column_count = 1,
    gap_single_client = true,
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
  },
  {
    name = TAGS[3],
    key = "t",
    column_count = 1,
    gap_single_client = true,
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
    gap = 0,
    selected = true,
  },
  {
    name = TAGS[4],
    key = "g",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
  }
}

local external = {
  {
    name = TAGS[6],
    key = "d",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
    selected = true,
  }
}

-- Standard dual monitors (builtin laptop + external, or 2 separate monitors)
local standard_primary = {
  {
    name = TAGS[1],
    key = "r",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
    master_fill_policy = "expand",
    master_count = 1,
    gap = 0,
  },
  {
    name = TAGS[8],
    key = "f",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
  },
  {
    name = TAGS[3],
    key = "t",
    column_count = 1,
    gap_single_client = true,
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
    selected = true,
    gap = 0
  },
  {
    name = TAGS[4],
    key = "x",
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
  },
  {
    name = TAGS[5],
    key = "c",
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
  },
  {
    name = TAGS[9],
    key = "p",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
    gap = 0
  },
  {
    name = TAGS[11],
    key = "b",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
  },
  {
    name = TAGS[13],
    key = "v",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
  },
}

local standard_secondary = {
  {
    name = TAGS[6],
    key = "d",
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
  },
  {
    name = TAGS[10],
    key = "a",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
    gap = 0,
    selected = true
  },
  {
    name = TAGS[7],
    key = "w",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
  },
  {
    name = TAGS[2],
    key = "s",
    column_count = 1,
    gap_single_client = true,
    layout = LAYOUT_MAX,
    master_fill_policy = "expand",
    master_width_factor = 0.5,
    gap = 0
  },
  {
    name = TAGS[12],
    key = "g",
    layout = LAYOUT_MAX,
    master_width_factor = 0.5,
    selected = true,
  }
}

return {
  single = single,
  dual = {
    ultrawide_left = ultrawide_left,
    ultrawide_right = ultrawide_right,
    primary = standard_primary,
    secondary = standard_secondary,
  },
  triple = {
    ultrawide_left = ultrawide_left,
    ultrawide_right = ultrawide_right,
    external = external,
  }
}
