-- core/modules/oblsk_voice/server/migrations/2026_08_15_223000_create_radio_presets_table.lua
--- Migration: Create radio_presets table, and copy any existing rows over
--- from oblsk_phone's phone_radio_presets (which a companion migration in
--- oblsk_phone drops afterward - see
--- core/plugins/oblsk_phone/server/migrations/2026_08_15_223500_drop_phone_radio_presets_table.lua).
--- Safe on a fresh install: phone_radio_presets won't exist yet, the copy
--- is skipped. Runs before any plugin migration - core/server/bootstrap.lua
--- runs every module's migrations before any plugin's, so this always lands
--- before oblsk_phone's drop.
return {
    up = function()
        Schema.create('radio_presets', function(table)
            table:id()
            table:uuid('character_id'):index()
            table:string('frequency', 20)
            table:string('label', 100):nullable()
            table:timestamps()
        end)

        if Schema.hasTable('phone_radio_presets') then
            local existingPresets = Database.query(
                'SELECT character_id, frequency, label, created_at, updated_at FROM phone_radio_presets'
            )
            for _, preset in ipairs(existingPresets or {}) do
                QueryBuilder.new('radio_presets'):insert({
                    character_id = preset.character_id,
                    frequency = preset.frequency,
                    label = preset.label,
                    created_at = preset.created_at,
                    updated_at = preset.updated_at,
                })
            end
            print('[Migration] Copied existing rows from phone_radio_presets into radio_presets')
        end

        print('[Migration] Created radio_presets table')
    end,

    down = function()
        Schema.drop('radio_presets')
        print('[Migration] Dropped radio_presets table')
    end
}
