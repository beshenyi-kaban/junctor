note
    description: "Append-only event log with rotating file sink."
    notes: "Lock-free: writes are serialized by the OS via O_APPEND. %
        %Rotation happens when the current file exceeds `max_bytes'."

class
    EVENT_LOG

create
    make

feature {NONE} -- Initialization

    make (a_dir: STRING; a_max_bytes: INTEGER)
        do
            dir := a_dir
            max_bytes := a_max_bytes
            current_path := a_dir + "/junctor.log"
            create file.make_open_append (current_path)
        end

feature -- Configuration

    dir: STRING
    max_bytes: INTEGER
    current_path: STRING

feature -- API

    info (msg: STRING)
        do
            write_line ("INFO", msg)
        end

    warn (msg: STRING)
        do
            write_line ("WARN", msg)
        end

    error (msg: STRING)
        do
            write_line ("ERROR", msg)
        end

feature -- Rotation

    rotate_if_needed
        local
            sz: INTEGER
            ts: STRING
            archived: STRING
        do
            sz := file.count
            if sz >= max_bytes then
                file.close
                ts := timestamp_for_filename
                archived := dir + "/junctor-" + ts + ".log"
                -- Move current to archive then reopen.
                file.rename_file (archived)
                create file.make_open_append (current_path)
            end
        end

feature {NONE} -- Implementation

    file: PLAIN_TEXT_FILE

    write_line (level: STRING; msg: STRING)
        local
            line: STRING
        do
            line := timestamp_iso + " [" + level + "] " + msg
            file.put_string (line)
            file.put_new_line
            -- Rotate after writing so we never split a record.
            rotate_if_needed
        end

    timestamp_iso: STRING
        local
            dt: DATE_TIME
        do
            create dt.make_now_utc
            Result := dt.formatted_out ("yyyy-[0]mm-[0]dd hh:[0]mi:[0]ss")
        end

    timestamp_for_filename: STRING
        local
            dt: DATE_TIME
        do
            create dt.make_now_utc
            Result := dt.formatted_out ("yyyymmdd-hhmiss")
        end

end
