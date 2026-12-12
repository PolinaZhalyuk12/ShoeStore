using System;
using System.Collections.Generic;
using System.Linq;
using System.Collections.ObjectModel;
using System.Globalization;
using System.Windows;
using Microsoft.Win32;

namespace ShoeStore;

// Строка размера в форме: размер и количество на складе
public class SizeRow
{
    public int Size { get; set; }
    public int Quantity { get; set; }

    public string DisplayText => Size + " — " + Quantity + " шт.";
}

public partial class ProductEditWindow : Window
{
    private readonly int? productId;
    private string currentPhoto;
    private string selectedPhotoFile;
    private readonly ObservableCollection<SizeRow> sizes = new ObservableCollection<SizeRow>();

    private readonly CultureInfo russian = new CultureInfo("ru-RU");

    public ProductEditWindow(int? productId)
    {
        InitializeComponent();
        this.productId = productId;

        SizesList.ItemsSource = sizes;
        LoadLists();

        if (productId == null)
        {
            HeaderText.Text = "Добавление товара";
            IdLabel.Visibility = Visibility.Collapsed;
            IdBox.Visibility = Visibility.Collapsed;
            PriceBox.Text = "0";
            DiscountBox.Text = "0";
            PhotoImage.Source = Products.LoadImage(null);
        }
        else
        {
            HeaderText.Text = "Редактирование товара";
            LoadProduct(productId.Value);
        }
    }

    private void LoadLists()
    {
        var db = Core.Context;
        CategoryBox.ItemsSource = db.Categories.AsNoTracking().OrderBy(c => c.CategoryName).ToList();
        SupplierBox.ItemsSource = db.Suppliers.AsNoTracking().OrderBy(s => s.SupplierName).ToList();
        ManufacturerBox.ItemsSource = db.Manufacturers.AsNoTracking().OrderBy(m => m.ManufacturerName).Select(m => m.ManufacturerName).ToList();
        UnitBox.ItemsSource = db.Units.AsNoTracking().OrderBy(u => u.UnitName).Select(u => u.UnitName).ToList();
    }

    private void LoadProduct(int id)
    {
        var db = Core.Context;
        var product = db.Products.Find(id);
        if (product == null)
        {
            MessageBox.Show("Этот товар уже удалён из базы данных. Список товаров будет обновлён.", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
            Loaded += (s, e) => DialogResult = true;
            return;
        }

        IdBox.Text = product.ProductId.ToString();
        ArticleBox.Text = product.Article;
        NameBox.Text = product.ProductName;
        CategoryBox.SelectedValue = product.CategoryId;
        DescriptionBox.Text = product.Description;
        SupplierBox.SelectedValue = product.SupplierId;
        PriceBox.Text = product.Price.ToString("0.00", russian);

        foreach (var size in db.ProductSizes.AsNoTracking().Where(s => s.ProductId == id).OrderBy(s => s.Size).ToList())
        {
            sizes.Add(new SizeRow { Size = size.Size, Quantity = size.Quantity });
        }
        DiscountBox.Text = product.Discount.ToString("0.##", russian);

        ManufacturerBox.Text = db.Manufacturers.AsNoTracking().FirstOrDefault(m => m.ManufacturerId == product.ManufacturerId)?.ManufacturerName;
        UnitBox.Text = db.Units.AsNoTracking().FirstOrDefault(u => u.UnitId == product.UnitId)?.UnitName;

        currentPhoto = product.Photo;
        PhotoImage.Source = Products.LoadImage(currentPhoto);
    }

    private void ChoosePhotoButton_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new OpenFileDialog();
        dialog.Title = "Выберите фото товара";
        dialog.Filter = "Изображения|*.jpg;*.jpeg;*.png;*.bmp";

        if (dialog.ShowDialog() != true) return;

        try
        {
            var preview = new System.Windows.Media.Imaging.BitmapImage();
            preview.BeginInit();
            preview.CacheOption = System.Windows.Media.Imaging.BitmapCacheOption.OnLoad;
            preview.UriSource = new Uri(dialog.FileName);
            preview.EndInit();

            PhotoImage.Source = preview;
            selectedPhotoFile = dialog.FileName;
        }
        catch (Exception)
        {
            MessageBox.Show("Не удалось открыть выбранный файл. Убедитесь, что это изображение в формате JPG, PNG или BMP.", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private void SaveButton_Click(object sender, RoutedEventArgs e)
    {
        var errors = new List<string>();

        string article = ArticleBox.Text.Trim();
        string name = NameBox.Text.Trim();
        string manufacturerName = ManufacturerBox.Text.Trim();
        string unitName = UnitBox.Text.Trim();

        if (article == "") errors.Add("Введите артикул.");
        if (name == "") errors.Add("Введите наименование товара.");
        if (CategoryBox.SelectedValue == null) errors.Add("Выберите категорию из списка.");
        if (manufacturerName == "") errors.Add("Укажите производителя.");
        if (SupplierBox.SelectedValue == null) errors.Add("Выберите поставщика из списка.");
        if (unitName == "") errors.Add("Укажите единицу измерения.");

        decimal price = 0;
        if (!decimal.TryParse(PriceBox.Text.Trim().Replace('.', ','), NumberStyles.Number, russian, out price) || price < 0)
            errors.Add("Цена должна быть числом не меньше 0 (например, 1999,90).");
        else if (Math.Round(price, 2) != price)
            errors.Add("В цене может быть не больше двух знаков после запятой.");

        if (sizes.Count == 0)
            errors.Add("Добавьте хотя бы один размер с количеством (поля «Размер» и «Количество», кнопка «Добавить»).");

        decimal discount = 0;
        if (!decimal.TryParse(DiscountBox.Text.Trim().Replace('.', ','), NumberStyles.Number, russian, out discount) || discount < 0 || discount > 100)
            errors.Add("Скидка должна быть числом от 0 до 100.");

        if (errors.Count > 0)
        {
            MessageBox.Show("Данные не сохранены. Исправьте ошибки:\n\n• " + string.Join("\n• ", errors), "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
            return;
        }

        try
        {
            var db = Core.Context;

            int currentProductId = productId ?? 0;
            bool articleExists = db.Products.Any(p => p.Article == article && p.ProductId != currentProductId);
            if (articleExists)
            {
                MessageBox.Show("Товар с артикулом «" + article + "» уже есть в базе. Введите другой артикул.", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
                return;
            }

            Products product;
            if (productId == null)
            {
                product = new Products();
                db.Products.Add(product);
            }
            else
            {
                product = db.Products.Find(productId.Value);
                if (product == null)
                {
                    MessageBox.Show("Редактируемый товар был удалён. Закройте окно и обновите список.", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
                    return;
                }
            }

            product.Article = article;
            product.ProductName = name;
            product.CategoryId = (int)CategoryBox.SelectedValue;
            product.Description = DescriptionBox.Text.Trim();
            product.SupplierId = (int)SupplierBox.SelectedValue;
            product.Price = price;
            product.Discount = discount;

            product.ManufacturerId = GetManufacturerId(manufacturerName);
            product.UnitId = GetUnitId(unitName);

            // сравниваем старые размеры с новыми: лишние удаляем, количество обновляем, новые добавляем
            var oldSizes = product.ProductSizes.ToList();
            foreach (var old in oldSizes)
            {
                var row = sizes.FirstOrDefault(s => s.Size == old.Size);
                if (row == null) db.ProductSizes.Remove(old);
                else old.Quantity = row.Quantity;
            }
            foreach (var row in sizes)
            {
                if (!oldSizes.Any(o => o.Size == row.Size))
                {
                    product.ProductSizes.Add(new ProductSizes { Size = row.Size, Quantity = row.Quantity });
                }
            }

            string oldPhoto = product.Photo;
            if (selectedPhotoFile != null)
            {
                product.Photo = Products.SavePhoto(selectedPhotoFile);
            }

            db.SaveChanges();

            if (selectedPhotoFile != null)
            {
                Products.DeletePhoto(oldPhoto);
            }

            DialogResult = true;
        }
        catch (Exception ex)
        {
            MessageBox.Show("Не удалось сохранить товар. Проверьте подключение к базе данных и повторите попытку.\n\n" + ex.Message, "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private int GetManufacturerId(string name)
    {
        var db = Core.Context;
        var manufacturer = db.Manufacturers.FirstOrDefault(m => m.ManufacturerName == name);
        if (manufacturer == null)
        {
            manufacturer = new Manufacturers { ManufacturerName = name };
            db.Manufacturers.Add(manufacturer);
            db.SaveChanges();
        }
        return manufacturer.ManufacturerId;
    }

    private int GetUnitId(string name)
    {
        var db = Core.Context;
        var unit = db.Units.FirstOrDefault(u => u.UnitName == name);
        if (unit == null)
        {
            unit = new Units { UnitName = name };
            db.Units.Add(unit);
            db.SaveChanges();
        }
        return unit.UnitId;
    }

    private void AddSizeButton_Click(object sender, RoutedEventArgs e)
    {
        int size;
        if (!int.TryParse(SizeBox.Text.Trim(), out size) || size < 30 || size > 50)
        {
            MessageBox.Show("Размер должен быть целым числом от 30 до 50.", "Предупреждение", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        int quantity;
        if (!int.TryParse(SizeQuantityBox.Text.Trim(), out quantity) || quantity < 0)
        {
            MessageBox.Show("Количество должно быть целым числом не меньше 0.", "Предупреждение", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        // если такой размер уже есть - заменяем количество
        var existing = sizes.FirstOrDefault(s => s.Size == size);
        if (existing != null) sizes.Remove(existing);

        sizes.Add(new SizeRow { Size = size, Quantity = quantity });
        var sorted = sizes.OrderBy(s => s.Size).ToList();
        sizes.Clear();
        foreach (var row in sorted) sizes.Add(row);

        SizeBox.Clear();
        SizeQuantityBox.Text = "1";
    }

    private void RemoveSizeButton_Click(object sender, RoutedEventArgs e)
    {
        var selected = SizesList.SelectedItem as SizeRow;
        if (selected == null)
        {
            MessageBox.Show("Выберите в списке размер, который нужно убрать.", "Предупреждение", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }
        sizes.Remove(selected);
    }

    private void BackButton_Click(object sender, RoutedEventArgs e)
    {
        DialogResult = false;
    }
}