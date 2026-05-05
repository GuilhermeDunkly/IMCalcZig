const std = @import("std");
const con = @import("./console.zig");
pub fn main(init: std.process.Init) !void {
    var console = con.IoBuffer.init(init.io);

    try console.print("Digite seu peso aqui: ", .{});
    const peso = try console.read(f64);

    try console.print("Digite sua altura aqui: ", .{});
    const altura = try console.read(f64);

    const imc = peso / (altura * altura);
    const avaliacao = if (imc < 18.00)
        "você está abaixo do peso"
    else if (imc > 23.86)
        "você está acima do peso"
    else
        "você está com um índice de gordura saudável";

    try console.print("{s}, e seu índice é: {d:.1} \n", .{ avaliacao, imc });
}
