using DotFoundry.Pages;
using DotFoundry.Tables;

namespace MyCompany.MyExtension;

[Page, Caption("Item Category Card")]
public class ItemCategoryCard : CardPage<ItemCategory>
{
    protected override void Build(CardBuilder<ItemCategory> card)
    {
        card.Group("General", g =>
        {
            g.Field(c => c.Code);
            g.Field(c => c.Description);
            g.Field(c => c.ItemCount);
        });
    }
}
