using Npgsql;
using SeiRjMonitor.Infrastructure.Persistence;
using Xunit;

namespace SeiRjMonitor.Tests.PersistenceTests;

public class NeonDatabaseUrlTests
{
    [Fact]
    public void DeveConverterUrlPostgresqlParaNpgsql()
    {
        const string url =
            "postgresql://sei_monitor_owner:1234Ra%2A@ep-lucky-band-pooler.c-2.sa-east-1.aws.neon.tech/" +
            "sei_monitor?sslmode=require&channel_binding=require";

        var normalizada = NeonDatabaseUrl.Normalizar(url);

        Assert.NotNull(normalizada);
        var conexao = new NpgsqlConnectionStringBuilder(normalizada);

        Assert.Equal("ep-lucky-band-pooler.c-2.sa-east-1.aws.neon.tech", conexao.Host);
        Assert.Equal(5432, conexao.Port);
        Assert.Equal("sei_monitor", conexao.Database);
        Assert.Equal("sei_monitor_owner", conexao.Username);
        Assert.Equal("1234Ra*", conexao.Password);
        Assert.Equal(SslMode.Require, conexao.SslMode);
    }

    [Fact]
    public void DeveAceitarConnectionStringJaNoFormatoNpgsql()
    {
        const string connectionString =
            "Host=localhost;Port=5432;Database=sei_monitor;Username=sei_monitor_app;Password=segredo";

        Assert.Equal(connectionString, NeonDatabaseUrl.Normalizar(connectionString));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void DeveDevolverNuloParaValorAusente(string? valor)
    {
        Assert.Null(NeonDatabaseUrl.Normalizar(valor));
    }

    [Fact]
    public void DeveDevolverNuloParaUrlDeOutroEsquema()
    {
        Assert.Null(NeonDatabaseUrl.ParaConnectionString("https://example.com/banco"));
    }
}
