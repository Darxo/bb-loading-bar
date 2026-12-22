::LoadingBar.HooksMod.hook("scripts/mapgen/templates/world/worldmap_generator", function(q) {
// New Functions
	// Generator version of vanilla fill(): same steps in the same order, but yields the ID of each step right before it runs, instead of calling __ping()
	// After a rejected world it starts over with "buildLandAndSea"
	q.LB_fillSteps <- function( _rect, _properties )
	{
		::Const.World.Buildings.reset();
		this.m.Tiles.resize(::Const.World.TerrainType.COUNT);

		for (local i = 0; i < ::Const.World.TerrainType.COUNT; ++i)
		{
			if (::Const.World.TerrainScript[i].len() != 0)
			{
				this.m.Tiles[i] = ::MapGen.get(::Const.World.TerrainScript[i]);
			}
		}

		this.m.WorldTiles.resize(_rect.W);
		for (local x = _rect.X; x < _rect.X + _rect.W; ++x)
		{
			this.m.WorldTiles[x] = [];
			this.m.WorldTiles[x].resize(_rect.H);

			for (local y = _rect.Y; y < _rect.Y + _rect.H; ++y)
			{
				this.m.WorldTiles[x][y] = ::World.getTileSquare(x, y);
			}
		}

		while (true)
		{
			yield "buildLandAndSea";
			this.buildLandAndSea(_rect);

			if (!this.isWorldAcceptable(_rect))
			{
				::logInfo("World rejected. Creating new one..."); // Same comment as in vanilla
				this.clearWorld(_rect);
				continue;
			}

			yield "buildElevation";
			this.buildElevation(_rect);

			yield "buildTerrain";
			// This call is missing in the decompiled vanilla fill(), but the game calls it (see the decompiled NX scripts)
			if (::Const.DLC.Desert)
			{
				this.buildTerrainDLC(_rect);
			}
			else
			{
				this.buildTerrain(_rect);
			}

			yield "defragmentTerrain";
			this.defragmentTerrain(_rect);

			if (::Const.DLC.Desert && !this.isDesertAcceptable(_rect))
			{
				::logInfo("World rejected. Creating new one...");
				this.clearWorld(_rect);
				continue;
			}

			::logInfo("World accepted.");
			break;
		}

		yield "removeStraits";
		this.removeStraits(_rect);
		yield "refineTerrain";
		this.refineTerrain(_rect, _properties);
		yield "buildSettlements";
		this.buildSettlements(_rect);
		yield "buildRoads";
		this.buildRoads(_rect, _properties);
		yield "refineSettlements";
		this.refineSettlements(_rect);
		yield "guaranteeAllBuildingsInSettlements";
		this.guaranteeAllBuildingsInSettlements();
		yield "buildAdditionalRoads";
		this.buildAdditionalRoads(_rect, _properties);
		yield "buildRoadSprites";
		this.buildRoadSprites(_rect, _properties);
		yield "buildLabels";
		this.buildLabels(_rect);

		if (::Const.DLC.Desert)
		{
			yield "buildAbandonedFortresses";
			this.buildAbandonedFortresses(_rect);
		}

		this.m.Tiles = [];
		this.m.WorldTiles = [];
	}
});
