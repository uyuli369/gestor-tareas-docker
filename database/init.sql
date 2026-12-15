CREATE TABLE IF NOT EXISTS tasks (
    id SERIAL PRIMARY KEY,
    title VARCHAR(120) NOT NULL,
    description TEXT DEFAULT '',
    priority VARCHAR(10) NOT NULL DEFAULT 'media'
        CHECK (priority IN ('alta','media','baja')),
    done BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    due_date DATE
);

INSERT INTO tasks (title, description, priority, due_date) VALUES
('Estudiar Docker', 'Repasar imágenes, contenedores y volúmenes', 'alta', CURRENT_DATE + 2),
('Entregar informe', 'Subir el PDF a la plataforma', 'media', CURRENT_DATE + 5),
('Pagar el internet', 'Revisar la factura del mes', 'alta', CURRENT_DATE - 1);
