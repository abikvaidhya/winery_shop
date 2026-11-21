import 'package:flutter/material.dart';
import 'package:image_viewer_pro/image_viewer_pro.dart';

class ImageViewer extends StatelessWidget {
  const ImageViewer({super.key, required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ImageViewerPro(
        images: [image],
        initialIndex: 0,
        showIndicator: true,
        showCloseButton: true,
        backgroundColor: Colors.transparent,
        indicatorAlignment: Alignment.center,
        activateIndicatorDotColor: Colors.white,
        indicatorColor: Colors.grey,
        indicatorDotHeight: 8.0,
        indicatorDotWidth: 8.0,
        indicatorSpacing: 16.0,
        indicatorPadding: EdgeInsets.only(bottom: 30),
        closeButtonSize: 30.0,
        closeButtonColor: Colors.white,
        closeButtonBackgroundColor: Colors.black54,
        closeButtonAlignment: Alignment.topRight,
        closeButtonPadding: EdgeInsets.only(top: 50, right: 20),
        enablePageFling: true,
        enableImageRotation: false,
        heroTagPrefix: "fullscreen_image_",
        networkHeaders: {"Authorization": "Bearer token"},
        enableSwipeToDismiss: true,
        transitionDuration: Duration(milliseconds: 500),
        transitionCurve: Curves.easeInOutCubic,
        allowImplicitScrolling: true,
        imagePadding: EdgeInsets.all(10),
        indicatorEffect: IndicatorEffect.wormEffect,
        imageFit: BoxFit.contain,
        customCloseButton: IconButton(
          icon: Icon(Icons.cancel, color: Colors.red, size: 40),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}
