-- Autocompletado (blink.cmp): <Tab> acepta lo del menú, salta al siguiente campo de
-- un snippet o indenta, según lo que haya en pantalla.
return {
  {
    "saghen/blink.cmp",
    opts = {
      completion = {
        -- Sin texto fantasma en gris: las sugerencias se ven solo en el menú.
        ghost_text = { enabled = false },
        -- No abrir solo el panel de documentación (firmas largas de Pyright,
        -- sobrecargas, etc.). El menú de autocompletado sigue igual.
        documentation = { auto_show = false },
      },
      keymap = {
        -- <Tab> prueba en este orden y se detiene en el primero que funciona:
        ["<Tab>"] = {
          -- 1. Si el menú está abierto, acepta el elemento elegido.
          "select_and_accept",
          -- 2. Si estás dentro de un snippet, salta al siguiente campo.
          "snippet_forward",
          -- 3. Si no hay nada, Tab normal (indenta).
          "fallback",
        },
      },
    },
  },
}
