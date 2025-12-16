Place your image assets for the application here.

Recommended filenames (used by UI):
- shop.png        — store / merchant image
- truck.png       — shipping / logistics image
- delivery.png    — delivery action image
- man.png         — customer avatar or customer-focused image
- waiter.png      — restaurant / staff avatar image

You can replace these with your own PNGs. The app has fallbacks — if an image is missing,
an icon will be shown instead.

To use these images, add them to `assets/images/` and run:

```powershell
cd backend
flutter pub get
flutter run
```

Note: Keep filename and path exact: `assets/images/<name>.png`.
This folder is for images used by the Foodia UI.

Place images for onboarding illustrations and icons here and reference them in the code via `AssetImage('assets/images/your_image.png')`.

Examples:
  - onboarding_1.png
  - onboarding_2.png
  - onboarding_3.png
  - customer.png
  - restaurant.png
  - icon_customer.png
  - icon_restaurant.png
