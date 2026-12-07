-- Desactivar la ventana automática de "signature help" (la lista de
-- parámetros/overloads que noice abre al escribir "(" ). Demasiada info.
-- El resto de noice (mensajes, cmdline, etc.) se queda igual.
return {
  {
    "folke/noice.nvim",
    opts = {
      lsp = {
        signature = { enabled = false },
      },
    },
  },
}
