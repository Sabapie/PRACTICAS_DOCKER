-- Insertar usuarios de demostración.

INSERT INTO public.users (name, email)
VALUES
    ('Ada Lovelace', 'ada@example.com'),
    ('Alan Turing', 'alan@example.com'),
    ('Grace Hopper', 'grace@example.com')

ON CONFLICT (email) DO NOTHING;