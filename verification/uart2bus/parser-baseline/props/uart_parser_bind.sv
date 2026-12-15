// Binds the property module into uart_parser; .* connects every port of uart_parser_props to the
// uart_parser port or internal signal of the same name.
bind uart_parser uart_parser_props u_props (.*);
