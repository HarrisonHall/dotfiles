function slipr --wraps=slipstream --description 'Wrapped slipstream reader'
    set current_timestamp (date +%s)
    set one_month_ago (math $current_timestamp - 2628000)

    set cleanup_command "
        WITH important_data(id) AS (
            SELECT distinct entries.id
            FROM entries
            INNER JOIN tags ON entries.id = tags.entry_id
                AND (tags.tag = 'read-later' OR tags.tag = 'archive' OR tags.tag = 'important')
        ),
        old_data(id) AS (
            SELECT entries.id FROM entries
            LEFT JOIN important_data ON important_data.id = entries.id
            WHERE important_data.id IS NULL
                AND entries.modified_timestamp < $one_month_ago
            LIMIT 10000
        )
        DELETE FROM entries
        WHERE id IN (SELECT id FROM old_data);

        WITH important_data(id) AS (
            SELECT distinct entries.id
            FROM entries
            INNER JOIN tags ON entries.id = tags.entry_id
                AND (tags.tag = 'read-later' OR tags.tag = 'archive' OR tags.tag = 'important')
        ),
        old_data(id) AS (
            SELECT tags.entry_id AS id FROM tags
            LEFT JOIN important_data ON important_data.id = tags.entry_id
            WHERE important_data.id IS NULL
                --AND entries.modified_timestamp < $one_month_ago
            LIMIT 10000
        )
        DELETE FROM tags
        WHERE entry_id IN (SELECT id FROM old_data);
    "

    sqlite3 \
        ~/.cache/slipstream/slip.db \
        $cleanup_command

    command slipstream -c ~/.config/slipstream/slipreader.toml read $argv
end
