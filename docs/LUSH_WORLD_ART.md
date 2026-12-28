# Lush world art: source and runtime

The revised game retains the existing world coordinates, movement predicates,
physical doors, dungeon room cells, combatants and camera framing. No story or
navigation was rewritten for this scenery pass.

* Terrain: 13 original painted 2×2 tile atlases; four variants chosen and
  mirrored by stable world coordinates. Dunes, snow, ash, grass, mountain and
  marsh palettes have different small brush patterns. Four independent
  transparent ground-cluster textures per biome avoid uniform giant leaves.
  Path-only shader variants discard a scalloped few pixels at the edge; no
  opaque base terrain or walkable dungeon tile is discarded.
* Dungeons: four subdued 48×48 flagstone arrangements per region. The existing
  48×48 emblem art remains in the repository for historical assets, but the
  actual renderer no longer samples these giant repeated motifs on floors.
* Trees: an original generated 16-cell transparent foliage sprite atlas with
  oak, riverside willow, conifer and tropical variants; ingested into 128×128
  production sprites with binary alpha and vivid color. Four matching
  snow-pine variants derive from the generated conifers. Each silhouette,
  branching structure, clusters of leaves and branch shadows are from the
  original generated artwork. No game imagery was copied.
* Battle vistas: six original generated scene sheets comprising 26 individual
  regional paintings (13 in the wilds, another 13 in their specific dungeon).
  Each was cropped and adaptively quantized into a 416×104 indexed-color PNG
  to preserve the intentional chunky nearest-neighbor pixel rendering. The
  practical art prompts specified distinct settings, natural scenery,
  irregular leaves and rock shapes, architectural identity, deep teal/cyan
  shadows, warm highlights, flowers, and no figures, UI or copied game imagery.
  All 26 are complete images rather than a palette tint over a reused scene.
* Actual outdoor battle floor has a softly scalloped worn clearing at the
  actor plane, surrounded by natural clustered plants or region minerals. The
  battle panorama sits behind all combatants and uses the same camera angle.

Production assets are portable base64 PNG entries in the lush override banks.
The runtime lazily checks these after earlier banks; a new key replaces its
legacy art deterministically. Source generators/packers are provided, and the
shipped PNG bytes are the final ready-to-use generated art. No external asset
service or API is needed at runtime. No money was spent.

The asset-level contact sheets verify the actual final indexed/nearest-filtered
art at production sizes, not a native gameplay screenshot. The headless Godot
tests validate data decoding, actual stage construction, camera placement
metadata and navigation. They cannot verify the user's native GPU presentation.
