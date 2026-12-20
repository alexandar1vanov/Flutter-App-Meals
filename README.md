# Рецепти - 233134

Flutter апликација за прикажување на рецепти, со податоци од
[TheMealDB API](https://www.themealdb.com/api.php).

## Функционалности

- **Почетен екран - категории** (`categories.php`): листа од картички со слика,
  име и краток опис на секоја категорија. Пребарувањето ги филтрира категориите
  по име. Повлекување надолу ја освежува листата.
- **Јадења по категорија** (`filter.php?c={category}`): клик на категорија отвора
  екран со сите јадења од неа во grid layout (слика и име). Пребарувањето го
  користи `search.php?s={query}` (со debounce од 400 ms) и ги задржува само
  јадењата од избраната категорија.
- **Детален рецепт** (`lookup.php?i={id}`): клик на јадење отвора рецепт со
  слика, име, категорија, кујна и тагови, состојки со мерка и слика,
  инструкции по чекори и YouTube линк (ако постои), кој се отвора надвор од
  апликацијата.
- **Рандом рецепт на денот** (`random.php`): копче (коцка) во AppBar на
  почетниот екран и на екранот со јадења прикажува целосен рандом рецепт.
  Копчето за мешање во AppBar вчитува друг рандом рецепт.
- Индикатор за вчитување, порака за грешка со копче „Обиди се повторно“ и
  порака кога пребарувањето нема резултати.

## Слики од екранот

<p>
  <img src="screenshots/01_categories.png" alt="Категории" width="220">
  <img src="screenshots/02_categories_search.png" alt="Пребарување категории" width="220">
  <img src="screenshots/03_meals_grid.png" alt="Јадења по категорија" width="220">
  <img src="screenshots/04_meals_search.png" alt="Пребарување јадења" width="220">
</p>
<p>
  <img src="screenshots/05_meal_detail.png" alt="Детален рецепт" width="220">
  <img src="screenshots/06_meal_detail_instructions_youtube.png" alt="Инструкции и YouTube линк" width="220">
  <img src="screenshots/07_random_meal.png" alt="Рандом рецепт на денот" width="220">
  <img src="screenshots/08_random_meal_instructions.png" alt="Рандом рецепт - инструкции" width="220">
</p>

## Структура

```
lib/
  main.dart                         апликација и тема
  models/
    category.dart                   Category (categories.php)
    meal_summary.dart               MealSummary: id, име, слика (filter.php)
    meal_detail.dart                MealDetail: целосен рецепт (lookup/search/random)
    ingredient.dart                 Ingredient: состојка и мерка
  services/
    meal_api_service.dart           HTTP клиент за TheMealDB, MealApiException
  screens/
    categories_screen.dart          почетен екран со категории и пребарување
    meals_screen.dart               grid со јадења од категорија и пребарување
    meal_detail_screen.dart         детален рецепт и рандом рецепт на денот
  widgets/
    category_card.dart              картичка за категорија
    meal_grid_tile.dart             плочка за јадење во grid
    search_field.dart               поле за пребарување
    random_meal_button.dart         копче во AppBar за рандом рецепт
    recipe_header.dart              SliverAppBar со слика и име на јадењето
    meal_info_chips.dart            категорија, кујна и тагови
    ingredient_list.dart            листа на состојки
    instruction_steps.dart          нумерирани чекори за подготовка
    youtube_link_card.dart          преглед и линк до YouTube видеото
    section_card.dart               картичка за секција од рецептот
    network_thumbnail.dart          слика од мрежа со placeholder
    status_views.dart               вчитување, грешка, празен резултат
test/
  fake_meal_api.dart                лажни одговори од API (без мрежа)
  models_and_service_test.dart      тестови за моделите и сервисот
  widget_test.dart                  тестови за екраните
```

## Пакети

- [`http`](https://pub.dev/packages/http) - повици кон API
- [`url_launcher`](https://pub.dev/packages/url_launcher) - отворање на YouTube линкот

## Стартување

```
flutter pub get
flutter run
flutter test
```
