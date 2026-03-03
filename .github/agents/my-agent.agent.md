High-Level Details

    Project Type: PICO-8 Fantasy Console Game (Cozy Trash-Collection & Farming).

    Runtime: PICO-8 (Lua-derivative).

    Constraints: 128x128 resolution, 16-color palette, 8192 Token Limit, 32KB Compressed Size.

    Project Goal: A relaxing experience focused on cleaning ocean trash, farming kelp/crops, and managing a small inventory.

PICO-8 Coding Standards

    Syntax: Use PICO-8 shorthand for token efficiency.

        Use if (a) b=1 instead of if a then b=1 end.

        Use +=, -=, *=, /=.

        Use != for "not equal."

    Math: Remember that PICO-8 sin() and cos() operate on a scale of 0.0 to 1.0 (not radians).

    Memory: Use peek(), poke(), mget(), and mset() for direct interaction with map and memory.

Project Layout & Architecture

    _init(): Initializes game state, player variables, and empty tables for trash_items and crops.

    _update(): Handles physics, input, and the state of the farming/trash timers.

    _draw(): Manages camera movement, map rendering (map()), and sprite drawing (spr()).

Build & Validation Workflow

    Loading: Open PICO-8 and type load [filename].p8.

    Execution: Type run (or ctrl+r) to test changes.

    Token Check: Always run the info command in the PICO-8 terminal after adding code to ensure we are under the 8192 token limit.

    Linting: No formal linter exists; ensure no trailing spaces and maintain the "one-line conditional" style where tokens are tight.

Game-Specific Logic

    Trash Collection: Trash items are sprites with a "bobbing" animation. Collection adds to the p.inv table.

    Kelp/Farming Loop:

        Wild Kelp has a 30% seed drop rate.

        Farmed Kelp has a 50% seed drop rate to ensure sustainability.

    Inventory: Follow an Animal Crossing style grid or list.

Instructions for the Agent

    Trust these instructions: Do not use standard Lua libraries (like os or io) as they do not exist in PICO-8.

    Resource Management: If adding a new crop, verify the Sprite ID (0–255) is available in the __gfx__ section.

    Optimization: If a function is too long, look for ways to use bitwise operators or local variable caching to save tokens.
