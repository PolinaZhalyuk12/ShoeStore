using System.Windows;

namespace ShoeStore;

public partial class App : Application
{
    public const string AdminRole = "Администратор";
    public const string ManagerRole = "Менеджер";
    public const string ClientRole = "Авторизированный клиент";

    // Кто сейчас вошёл в систему; null - значит гость
    public static Users CurrentUser { get; set; }

    public static bool IsAdmin => CurrentUser != null && CurrentUser.Roles.RoleName == AdminRole;

    public static bool IsManager => CurrentUser != null && CurrentUser.Roles.RoleName == ManagerRole;

    // поиск, фильтр и сортировка доступны менеджеру и администратору
    public static bool CanSearch => IsAdmin || IsManager;

    public static string UserName => CurrentUser == null ? "Гость" : CurrentUser.FullName;
}
