local scriptDir = arg[0]:match('(.*/)') or './'

local schemaCalls = {}
Schema = {
    create = function(name, callback)
        schemaCalls[#schemaCalls + 1] = name
        local blueprint = {}
        for _, method in ipairs({'id', 'uuid', 'string', 'timestamps', 'index', 'nullable'}) do
            blueprint[method] = function(self) return self end
        end
        callback(blueprint)
    end,
    hasTable = function(name) return name == 'phone_radio_presets' end,
    drop = function() end,
}

local rows = {
    { character_id = '019535d6-8c00-7abc-8def-0123456789ab', frequency = '155.475', label = 'Dispatch',
        created_at = '2026-08-01 00:00:00', updated_at = '2026-08-01 00:00:00' },
    { character_id = '019535d6-8c00-7abc-8def-0123456789ac', frequency = '46.550', label = nil,
        created_at = '2026-08-02 00:00:00', updated_at = '2026-08-02 00:00:00' },
}
Database = {
    query = function(sql)
        assert(sql:find('SELECT character_id, frequency, label', 1, true), 'migration selects source rows')
        return rows
    end,
}

local inserted = {}
QueryBuilder = {
    new = function(tableName)
        assert(tableName == 'radio_presets', 'copies into the new table through the ORM')
        return { insert = function(_, attributes)
            inserted[#inserted + 1] = attributes
            return '019535d6-8c00-7abc-8def-0123456789b0'
        end }
    end,
}

local migration = assert(loadfile(scriptDir .. '../server/migrations/2026_08_15_223000_create_radio_presets_table.lua'))()
migration.up()
assert(#schemaCalls == 1 and schemaCalls[1] == 'radio_presets')
assert(#inserted == 2, 'every source row is copied')
assert(inserted[1].character_id == rows[1].character_id and inserted[1].frequency == rows[1].frequency)
assert(inserted[2].character_id == rows[2].character_id and inserted[2].label == nil)
assert(inserted[1].id == nil and inserted[2].id == nil, 'ORM generates each new UUID primary key')

print('Radio preset UUID migration copy: passed')
