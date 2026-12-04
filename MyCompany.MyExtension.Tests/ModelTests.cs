using DotFoundry.Testing;

namespace MyCompany.MyExtension.Tests;

/// <summary>Sin base de datos: la extensión compila como la compila la plataforma y su paquete pasa la validación de «Extensions».</summary>
public class ModelTests
{
    [Fact]
    public void The_extension_compiles_without_metadata_errors()
    {
        var model = DotFoundryAssert.CompilesWithoutErrors(typeof(Item).Assembly);
        Assert.NotNull(model.FindTable(typeof(Item)));
        Assert.NotNull(model.FindPage(typeof(ItemCard).FullName!));
    }

    [Fact]
    public void The_built_package_is_valid()
        => DotFoundryAssert.PackageIsValid(DotFoundryPackages.Built("mycompany.myextension"));
}
