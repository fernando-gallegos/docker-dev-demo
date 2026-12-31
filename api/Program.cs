using Microsoft.Data.SqlClient;

var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();
var cs = builder.Configuration.GetConnectionString("Default")
    ?? throw new InvalidOperationException("Falta ConnectionStrings__Default");

app.MapGet("/", () => new { app = "demo-api", endpoints = new[] { "/health", "/customers", "/products" } });

app.MapGet("/health", async () =>
{
    await using var c = new SqlConnection(cs);
    await c.OpenAsync();
    return Results.Ok(new { status = "ok", db = "up" });
});

app.MapGet("/customers", async () =>
    await Query("SELECT Id, Email, Name FROM dbo.Customers ORDER BY Id",
        r => new { id = r.GetInt32(0), email = r.GetString(1), name = r.GetString(2) }));

app.MapGet("/products", async () =>
    await Query("SELECT Id, Sku, Name, Price FROM dbo.Products ORDER BY Id",
        r => new { id = r.GetInt32(0), sku = r.GetString(1), name = r.GetString(2), price = r.GetDecimal(3) }));

app.Run();

async Task<List<T>> Query<T>(string sql, Func<SqlDataReader, T> map)
{
    await using var c = new SqlConnection(cs);
    await c.OpenAsync();
    await using var cmd = new SqlCommand(sql, c);
    await using var r = await cmd.ExecuteReaderAsync();
    var list = new List<T>();
    while (await r.ReadAsync()) list.Add(map(r));
    return list;
}
