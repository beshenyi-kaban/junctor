note
    description: "Wayside signal. Three-aspect: red (danger), yellow (caution), green (clear)."

class
    SIGNAL

create
    make

feature {NONE} -- Initialization

    make (a_id: STRING)
        do
            id := a_id
            aspect := aspect_red
        end

feature -- Constants

    aspect_red:    INTEGER = 0
    aspect_yellow: INTEGER = 1
    aspect_green:  INTEGER = 2

feature -- Identity

    id: STRING

feature -- State

    aspect: INTEGER

    is_at_danger: BOOLEAN
        do
            Result := aspect = aspect_red
        end

feature {INTERLOCKING} -- Aspect control

    set_aspect (a: INTEGER)
        require
            valid: a >= aspect_red and a <= aspect_green
        do
            aspect := a
        end

    clear_to_proceed (next_signal_at_danger: BOOLEAN)
            -- Set the most permissive aspect consistent with the next
            -- signal: green if the next is clear, yellow if the next is
            -- at danger (driver must be ready to stop).
        do
            if next_signal_at_danger then
                aspect := aspect_yellow
            else
                aspect := aspect_green
            end
        end

    set_to_danger
        do
            aspect := aspect_red
        end

invariant
    valid_aspect: aspect >= aspect_red and aspect <= aspect_green

end
