CREATE TYPE seat_status AS ENUM ('available', 'held', 'confirmed');
CREATE TYPE reservation_status AS ENUM ('confirmed','cancelled');

CREATE TABLE shows (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(255) NOT NULL,
    price_paise int NOT NULL CHECK (price_paise > -1),
    per_user_limit int NOT NULL DEFAULT 4 CHECK (per_user_limit > 0)
);

CREATE TABLE users (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY
);

CREATE TABLE reservations(
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id bigint NOT NULL REFERENCES users(id),
    show_id bigint NOT NULL REFERENCES shows(id),
    idempotency_key varchar(100) NOT NULL,
    requested_seats text[] NOT NULL,
    amount_paise int NOT NULL CHECK (amount_paise > -1),
    status reservation_status NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (user_id, idempotency_key)
);

CREATE TABLE seats (
    label varchar(5) NOT NULL,
    show_id bigint REFERENCES shows(id) NOT NULL,
    status seat_status NOT NULL DEFAULT 'available',
    reservation_id bigint REFERENCES reservations(id),
    PRIMARY KEY (show_id, label)
);

CREATE TABLE user_show_holds (
    user_id bigint NOT NULL REFERENCES users(id),
    show_id bigint NOT NULL REFERENCES shows(id),
    seat_count int DEFAULT 0 NOT NULL CHECK (seat_count >= 0),
    PRIMARY KEY (user_id, show_id)
);


