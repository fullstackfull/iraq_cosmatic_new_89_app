// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:syriapharmacy/features/address/controllers/address_controller.dart';
// import 'package:syriapharmacy/features/cart/domain/models/cart_model.dart';
// import 'package:syriapharmacy/features/checkout/controllers/checkout_controller.dart';
// import 'package:syriapharmacy/features/checkout/widgets/checkout_condition_checkbox.dart';
// import 'package:syriapharmacy/features/checkout/widgets/order_place_bottomsheet_widget.dart';
// import 'package:syriapharmacy/features/checkout/widgets/payment_method_bottom_sheet_widget.dart';
// import 'package:syriapharmacy/features/profile/controllers/profile_contrroller.dart';
// import 'package:syriapharmacy/features/shipping/controllers/shipping_controller.dart';
// import 'package:syriapharmacy/helper/cart_healper.dart';
// import 'package:syriapharmacy/helper/debounce_helper.dart';
// import 'package:syriapharmacy/helper/price_converter.dart';
// import 'package:syriapharmacy/helper/route_healper.dart';
// import 'package:syriapharmacy/localization/language_constrants.dart';
// import 'package:syriapharmacy/main.dart';
// import 'package:syriapharmacy/features/auth/controllers/auth_controller.dart';
// import 'package:syriapharmacy/features/cart/controllers/cart_controller.dart';
// import 'package:syriapharmacy/features/coupon/controllers/coupon_controller.dart';
// import 'package:syriapharmacy/features/splash/controllers/splash_controller.dart';
// import 'package:syriapharmacy/utill/custom_themes.dart';
// import 'package:syriapharmacy/utill/dimensions.dart';
// import 'package:syriapharmacy/common/basewidget/amount_widget.dart';
// import 'package:syriapharmacy/common/basewidget/animated_custom_dialog_widget.dart';
// import 'package:syriapharmacy/common/basewidget/custom_app_bar_widget.dart';
// import 'package:syriapharmacy/common/basewidget/custom_button_widget.dart';
// import 'package:syriapharmacy/common/basewidget/show_custom_snakbar_widget.dart';
// import 'package:syriapharmacy/common/basewidget/custom_textfield_widget.dart';
// import 'package:syriapharmacy/features/checkout/widgets/choose_payment_widget.dart';
// import 'package:syriapharmacy/features/checkout/widgets/coupon_apply_widget.dart';
// import 'package:syriapharmacy/features/checkout/widgets/shipping_details_widget.dart';
// import 'package:syriapharmacy/features/checkout/widgets/wallet_payment_widget.dart';
// import 'package:provider/provider.dart';
//
// import '../../../services/meta_tracking_service.dart';
//
// class CheckoutScreen extends StatefulWidget {
//   final List<CartModel> cartList;
//   final bool fromProductDetails;
//   final double totalOrderAmount;
//   final double shippingFee;
//   final double discount;
//   final double tax;
//   final int? sellerId;
//   final bool onlyDigital;
//   final bool hasPhysical;
//   final int quantity;
//
//   const CheckoutScreen(
//       {super.key,
//       required this.cartList,
//       this.fromProductDetails = false,
//       required this.discount,
//       required this.tax,
//       required this.totalOrderAmount,
//       required this.shippingFee,
//       this.sellerId,
//       this.onlyDigital = false,
//       required this.quantity,
//       required this.hasPhysical});
//
//   @override
//   CheckoutScreenState createState() => CheckoutScreenState();
// }
//
// class CheckoutScreenState extends State<CheckoutScreen> {
//   final GlobalKey<ScaffoldMessengerState> _scaffoldKey =
//       GlobalKey<ScaffoldMessengerState>();
//   final TextEditingController _controller = TextEditingController();
//   final GlobalKey<FormState> passwordFormKey = GlobalKey<FormState>();
//
//   final FocusNode _orderNoteNode = FocusNode();
//   double _order = 0;
//   double _tax = 0;
//   late bool _billingAddress;
//   double? _couponDiscount;
//   double? _referralDiscount;
//
//   DebounceHelper debounceHelper = DebounceHelper(milliseconds: 500);
//   SplashController splashController =
//       Provider.of<SplashController>(Get.context!, listen: false);
//
//   @override
//   void initState() {
//     super.initState();
//     Provider.of<AddressController>(context, listen: false).getAddressList();
//     Provider.of<CheckoutController>(context, listen: false)
//         .getReferralAmount('0');
//     Provider.of<CouponController>(context, listen: false)
//         .removePrevCouponData();
//     Provider.of<CartController>(context, listen: false).getCartData(context);
//     Provider.of<CheckoutController>(context, listen: false)
//         .resetPaymentMethod();
//     Provider.of<ShippingController>(context, listen: false)
//         .getChosenShippingMethod(context);
//     if (splashController.configModel != null &&
//         splashController.configModel!.offlinePayment != null) {
//       Provider.of<CheckoutController>(context, listen: false)
//           .getOfflinePaymentList();
//     }
//
//     if (Provider.of<AuthController>(context, listen: false).isLoggedIn()) {
//       Provider.of<CouponController>(context, listen: false)
//           .getAvailableCouponList();
//     }
//
//     if (Provider.of<CheckoutController>(context, listen: false).isAcceptTerms) {
//       Provider.of<CheckoutController>(context, listen: false)
//           .toggleTermsCheck(isUpdate: false);
//     }
//
//     _billingAddress = Provider.of<SplashController>(Get.context!, listen: false)
//             .configModel!
//             .billingInputByCustomer ==
//         1;
//     Provider.of<CheckoutController>(context, listen: false).clearData();
//
//     if (splashController.configModel?.systemTaxIncludeStatus != 1) {
//       _tax = widget.tax;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     _order = widget.totalOrderAmount + widget.discount;
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       key: _scaffoldKey,
//       bottomNavigationBar:
//           Consumer<AddressController>(builder: (context, locationProvider, _) {
//         return Consumer<CheckoutController>(
//             builder: (context, orderProvider, child) {
//           return Consumer<CouponController>(
//               builder: (context, couponProvider, _) {
//             if (splashController.configModel?.systemTaxIncludeStatus != 1) {
//               _tax = CartHelper().calculateVatTax(
//                   Provider.of<CartController>(context, listen: false).cartList);
//             }
//             return Consumer<CartController>(
//                 builder: (context, cartProvider, _) {
//               return Consumer<ProfileController>(
//                   builder: (context, profileProvider, _) {
//                 return orderProvider.isLoading
//                     ? const Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                             SizedBox(
//                                 width: 30,
//                                 height: 30,
//                                 child: CircularProgressIndicator())
//                           ])
//                     : Container(
//                         padding: const EdgeInsets.fromLTRB(
//                           Dimensions.paddingSizeDefault,
//                           Dimensions.paddingSizeDefault,
//                           Dimensions.paddingSizeDefault,
//                           Dimensions.paddingSizeLarge,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Theme.of(context).cardColor,
//                           borderRadius: const BorderRadius.vertical(
//                               top: Radius.circular(24)),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withValues(alpha: 0.05),
//                               blurRadius: 20,
//                               offset: const Offset(0, -5),
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             const CheckoutConditionCheckBox(),
//                             const SizedBox(height: Dimensions.paddingSizeSmall),
//                             //// الزر تبع المتابعة بالحجز ====================
//                             CustomButton(
//                               onTap: (orderProvider.isLoading ||
//                                       !orderProvider.isAcceptTerms)
//                                   ? null
//                                   : () async {
//                                       if (orderProvider.addressIndex == null &&
//                                           widget.hasPhysical) {
//                                         RouterHelper.getSavedAddressListRoute(
//                                             fromGuest:
//                                                 !Provider.of<AuthController>(
//                                                         context,
//                                                         listen: false)
//                                                     .isLoggedIn());
//                                         showCustomSnackBarWidget(
//                                             getTranslated(
//                                                 'select_a_shipping_address',
//                                                 context),
//                                             Get.context!,
//                                             snackBarType: SnackBarType.warning);
//                                       } else if ((orderProvider
//                                                   .billingAddressIndex ==
//                                               null &&
//                                           !widget.hasPhysical &&
//                                           !_billingAddress)) {
//                                         showCustomSnackBarWidget(
//                                             getTranslated(
//                                                 'you_cant_place_order_of_digital_product_without_billing_address',
//                                                 context),
//                                             Get.context!,
//                                             snackBarType: SnackBarType.warning);
//                                       } else if ((orderProvider
//                                                       .billingAddressIndex ==
//                                                   null &&
//                                               !widget.hasPhysical &&
//                                               !orderProvider.sameAsBilling &&
//                                               _billingAddress) ||
//                                           (orderProvider.billingAddressIndex ==
//                                                   null &&
//                                               _billingAddress &&
//                                               !orderProvider.sameAsBilling)) {
//                                         RouterHelper
//                                             .getSavedBillingAddressListRoute(
//                                                 fromGuest: !Provider.of<
//                                                             AuthController>(
//                                                         context,
//                                                         listen: false)
//                                                     .isLoggedIn());
//                                         showCustomSnackBarWidget(
//                                             getTranslated(
//                                                 'select_a_billing_address',
//                                                 context),
//                                             Get.context!,
//                                             snackBarType: SnackBarType.warning);
//                                       } else {
//                                         if (!orderProvider
//                                                 .isCheckCreateAccount ||
//                                             (orderProvider
//                                                     .isCheckCreateAccount &&
//                                                 (passwordFormKey.currentState
//                                                         ?.validate() ??
//                                                     false))) {
//                                           String orderNote = orderProvider
//                                               .orderNoteController.text
//                                               .trim();
//                                           String couponCode =
//                                               couponProvider.discount != null &&
//                                                       couponProvider.discount !=
//                                                           0
//                                                   ? couponProvider.couponCode
//                                                   : '';
//                                           String couponCodeAmount =
//                                               couponProvider.discount != null &&
//                                                       couponProvider.discount !=
//                                                           0
//                                                   ? couponProvider.discount
//                                                       .toString()
//                                                   : '0';
//
//                                           String addressId =
//                                               orderProvider.addressIndex != null
//                                                   ? locationProvider
//                                                       .addressList![
//                                                           orderProvider
//                                                               .addressIndex!]
//                                                       .id
//                                                       .toString()
//                                                   : '';
//
//                                           String billingAddressId =
//                                               (_billingAddress)
//                                                   ? !orderProvider.sameAsBilling
//                                                       ? locationProvider
//                                                           .addressList![
//                                                               orderProvider
//                                                                   .billingAddressIndex!]
//                                                           .id
//                                                           .toString()
//                                                       : locationProvider
//                                                           .addressList![
//                                                               orderProvider
//                                                                   .addressIndex!]
//                                                           .id
//                                                           .toString()
//                                                   : '';
//
//                                           if (orderProvider
//                                                   .paymentMethodIndex !=
//                                               -1) {
//                                             orderProvider.digitalPaymentPlaceOrder(
//                                                 orderNote: orderNote,
//                                                 customerId: Provider.of<
//                                                                 AuthController>(
//                                                             context,
//                                                             listen: false)
//                                                         .isLoggedIn()
//                                                     ? profileProvider
//                                                         .userInfoModel?.id
//                                                         .toString()
//                                                     : Provider.of<
//                                                                 AuthController>(
//                                                             context,
//                                                             listen: false)
//                                                         .getGuestToken(),
//                                                 addressId: addressId,
//                                                 billingAddressId:
//                                                     billingAddressId,
//                                                 couponCode: couponCode,
//                                                 couponDiscount:
//                                                     couponCodeAmount,
//                                                 paymentMethod: orderProvider
//                                                     .selectedDigitalPaymentMethodName);
//                                           } else if (orderProvider
//                                                   .isCODChecked &&
//                                               !widget.onlyDigital) {
//                                             orderProvider.placeOrder(
//                                                 callback: _callback,
//                                                 addressID: addressId,
//                                                 couponCode: couponCode,
//                                                 couponAmount: couponCodeAmount,
//                                                 billingAddressId:
//                                                     billingAddressId,
//                                                 orderNote: orderNote);
//                                           } else if (orderProvider
//                                               .isOfflineChecked) {
//                                             // Navigator.of(context).push(MaterialPageRoute(builder: (_)=> OfflinePaymentScreen(payableAmount: _order + widget.shippingFee - widget.discount - (_referralDiscount ?? 0) - _couponDiscount! + _tax, callback: _callback)));
//                                             RouterHelper
//                                                 .getOfflinePaymentScreen(
//                                                     payableAmount: (_order +
//                                                         widget.shippingFee -
//                                                         widget.discount -
//                                                         (_referralDiscount ??
//                                                             0) -
//                                                         _couponDiscount! +
//                                                         _tax),
//                                                     callback: _callback);
//                                           } else if (orderProvider
//                                               .isWalletChecked) {
//                                             showAnimatedDialog(
//                                                 context,
//                                                 WalletPaymentWidget(
//                                                     currentBalance:
//                                                         profileProvider
//                                                                 .balance ??
//                                                             0,
//                                                     orderAmount: _order +
//                                                         widget.shippingFee -
//                                                         widget.discount -
//                                                         (_referralDiscount ??
//                                                             0) -
//                                                         _couponDiscount! +
//                                                         _tax,
//                                                     onTap: () {
//                                                       if (profileProvider
//                                                               .balance! <
//                                                           (_order +
//                                                               widget
//                                                                   .shippingFee -
//                                                               widget.discount -
//                                                               (_referralDiscount ??
//                                                                   0) -
//                                                               _couponDiscount! +
//                                                               _tax)) {
//                                                         showCustomSnackBarWidget(
//                                                             getTranslated(
//                                                                 'insufficient_balance',
//                                                                 context),
//                                                             context,
//                                                             snackBarType:
//                                                                 SnackBarType
//                                                                     .warning);
//                                                       } else {
//                                                         Navigator.pop(context);
//                                                         orderProvider.placeOrder(
//                                                             callback: _callback,
//                                                             wallet: true,
//                                                             addressID:
//                                                                 addressId,
//                                                             couponCode:
//                                                                 couponCode,
//                                                             couponAmount:
//                                                                 couponCodeAmount,
//                                                             billingAddressId:
//                                                                 billingAddressId,
//                                                             orderNote:
//                                                                 orderNote);
//                                                       }
//                                                     }),
//                                                 dismissible: false,
//                                                 willFlip: true);
//                                           } else {
//                                             showModalBottomSheet(
//                                               context: context,
//                                               isScrollControlled: true,
//                                               backgroundColor:
//                                                   Colors.transparent,
//                                               builder: (c) {
//                                                 return PaymentMethodBottomSheetWidget(
//                                                     onlyDigital:
//                                                         widget.onlyDigital);
//                                               },
//                                             );
//                                           }
//                                         }
//                                       }
//                                     },
//                               buttonText:
//                                   '${getTranslated('proceed', context)}',
//                             )
//                           ],
//                         ),
//                       );
//               });
//             });
//           });
//         });
//       }),
//       appBar: CustomAppBar(title: getTranslated('checkout', context)),
//       body: Consumer<AuthController>(builder: (context, authProvider, _) {
//         return Consumer<CheckoutController>(
//             builder: (context, orderProvider, _) {
//           return Column(
//             children: [
//               Expanded(
//                 child: ListView(
//                   physics: const BouncingScrollPhysics(),
//                   padding: const EdgeInsets.all(0),
//                   children: [
//                     SizedBox(height: Dimensions.paddingSizeSmall),
//                     Padding(
//                       padding: const EdgeInsets.only(
//                           bottom: Dimensions.paddingSizeDefault),
//                       child: ShippingDetailsWidget(
//                         hasPhysical: widget.hasPhysical,
//                         billingAddress: _billingAddress,
//                         passwordFormKey: passwordFormKey,
//                       ),
//                     ),
//                     if (Provider.of<AuthController>(context, listen: false)
//                         .isLoggedIn())
//                       Padding(
//                         padding: const EdgeInsets.only(
//                             bottom: Dimensions.paddingSizeSmall),
//                         child: CouponApplyWidget(
//                           couponController: _controller,
//                           orderAmount: _order,
//                         ),
//                       ),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 0),
//                       child:
//                           ChoosePaymentWidget(onlyDigital: widget.onlyDigital),
//                     ),
//                     SizedBox(height: Dimensions.paddingSizeSmall),
//                     Container(
//                       margin: const EdgeInsets.symmetric(
//                           horizontal: Dimensions.paddingSizeDefault,
//                           vertical: Dimensions.paddingSizeExtraSmall),
//                       decoration: BoxDecoration(
//                         color: Theme.of(context).cardColor,
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(
//                             color: Theme.of(context)
//                                 .primaryColor
//                                 .withValues(alpha: 0.08),
//                             width: 1.2),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withValues(alpha: 0.03),
//                             blurRadius: 15,
//                             offset: const Offset(0, 5),
//                           )
//                         ],
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: const EdgeInsets.all(
//                                 Dimensions.paddingSizeDefault),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.all(8),
//                                   decoration: BoxDecoration(
//                                     color: Theme.of(context)
//                                         .primaryColor
//                                         .withValues(alpha: 0.08),
//                                     shape: BoxShape.circle,
//                                   ),
//                                   child: Icon(Icons.receipt_long_rounded,
//                                       color: Theme.of(context).primaryColor,
//                                       size: 20),
//                                 ),
//                                 const SizedBox(
//                                     width: Dimensions.paddingSizeSmall),
//                                 Text(
//                                   getTranslated('order_summary', context) ?? '',
//                                   style: textBold.copyWith(
//                                     fontSize: Dimensions.fontSizeLarge,
//                                     color: Theme.of(context)
//                                         .textTheme
//                                         .bodyLarge
//                                         ?.color,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const Divider(height: 1, thickness: 0.5),
//                           Padding(
//                             padding: const EdgeInsets.all(
//                                 Dimensions.paddingSizeDefault),
//                             child: Consumer<CheckoutController>(
//                               builder: (context, checkoutController, child) {
//                                 _couponDiscount =
//                                     Provider.of<CouponController>(context)
//                                             .discount ??
//                                         0;
//                                 _referralDiscount =
//                                     Provider.of<CheckoutController>(context)
//                                             .referralAmount
//                                             ?.amount ??
//                                         0;
//                                 return Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     widget.quantity > 1
//                                         ? AmountWidget(
//                                             title:
//                                                 '${getTranslated('sub_total', context)} ${' (${widget.quantity} ${getTranslated('items', context)}) '}',
//                                             amount: PriceConverter.convertPrice(
//                                                 context, _order),
//                                           )
//                                         : AmountWidget(
//                                             title:
//                                                 '${getTranslated('sub_total', context)} ${'(${widget.quantity} ${getTranslated('item', context)})'}',
//                                             amount: PriceConverter.convertPrice(
//                                                 context, _order),
//                                           ),
//                                     AmountWidget(
//                                       title: getTranslated(
//                                           'shipping_fee', context),
//                                       amount: PriceConverter.convertPrice(
//                                           context, widget.shippingFee),
//                                     ),
//                                     AmountWidget(
//                                       title: getTranslated('discount', context),
//                                       amount: PriceConverter.convertPrice(
//                                           context, widget.discount),
//                                     ),
//                                     AmountWidget(
//                                       title: getTranslated(
//                                           'coupon_voucher', context),
//                                       amount: PriceConverter.convertPrice(
//                                           context, _couponDiscount),
//                                     ),
//                                     if (splashController.configModel
//                                             ?.systemTaxIncludeStatus !=
//                                         1)
//                                       AmountWidget(
//                                         title: getTranslated('tax', context),
//                                         amount: PriceConverter.convertPrice(
//                                             context, _tax),
//                                       ),
//                                     if ((_referralDiscount ?? 0) > 0)
//                                       AmountWidget(
//                                         title: getTranslated(
//                                             'referral_discount', context),
//                                         amount: PriceConverter.convertPrice(
//                                             context, _referralDiscount),
//                                       ),
//                                     const Divider(
//                                         height: Dimensions.paddingSizeDefault,
//                                         thickness: 0.5),
//                                     Container(
//                                       padding: const EdgeInsets.all(
//                                           Dimensions.paddingSizeSmall),
//                                       decoration: BoxDecoration(
//                                         color: Theme.of(context)
//                                             .primaryColor
//                                             .withValues(alpha: 0.05),
//                                         borderRadius: BorderRadius.circular(12),
//                                         border: Border.all(
//                                             color: Theme.of(context)
//                                                 .primaryColor
//                                                 .withValues(alpha: 0.1),
//                                             width: 1),
//                                       ),
//                                       child: AmountWidget(
//                                         fontSize: Dimensions.fontSizeLarge,
//                                         isTitleBlack: true,
//                                         title:
//                                             '${getTranslated('total_payable', context)} ${Provider.of<SplashController>(Get.context!, listen: false).configModel?.systemTaxIncludeStatus == 1 ? getTranslated('inc_vat_tax', context) : ''} ',
//                                         amount: PriceConverter.convertPrice(
//                                           context,
//                                           (_order +
//                                               widget.shippingFee -
//                                               (_referralDiscount ?? 0) -
//                                               widget.discount -
//                                               _couponDiscount! +
//                                               _tax),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 );
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                     )
//                         .animate()
//                         .fadeIn(duration: 350.ms)
//                         .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
//                     Container(
//                       margin: const EdgeInsets.symmetric(
//                           horizontal: Dimensions.paddingSizeDefault,
//                           vertical: Dimensions.paddingSizeExtraSmall),
//                       decoration: BoxDecoration(
//                         color: Theme.of(context).cardColor,
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(
//                             color: Theme.of(context)
//                                 .primaryColor
//                                 .withValues(alpha: 0.08),
//                             width: 1.2),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withValues(alpha: 0.03),
//                             blurRadius: 15,
//                             offset: const Offset(0, 5),
//                           )
//                         ],
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: const EdgeInsets.all(
//                                 Dimensions.paddingSizeDefault),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.all(8),
//                                   decoration: BoxDecoration(
//                                     color: Theme.of(context)
//                                         .primaryColor
//                                         .withValues(alpha: 0.08),
//                                     shape: BoxShape.circle,
//                                   ),
//                                   child: Icon(Icons.note_alt_outlined,
//                                       color: Theme.of(context).primaryColor,
//                                       size: 20),
//                                 ),
//                                 const SizedBox(
//                                     width: Dimensions.paddingSizeSmall),
//                                 Text(
//                                   '${getTranslated('order_note', context)}',
//                                   style: textBold.copyWith(
//                                     fontSize: Dimensions.fontSizeLarge,
//                                     color: Theme.of(context)
//                                         .textTheme
//                                         .bodyLarge
//                                         ?.color,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const Divider(height: 1, thickness: 0.5),
//                           Padding(
//                             padding: const EdgeInsets.all(
//                                 Dimensions.paddingSizeDefault),
//                             child: CustomTextFieldWidget(
//                               hintText: getTranslated('enter_note', context),
//                               inputType: TextInputType.multiline,
//                               inputAction: TextInputAction.done,
//                               maxLines: 3,
//                               focusNode: _orderNoteNode,
//                               controller: orderProvider.orderNoteController,
//                             ),
//                           ),
//                         ],
//                       ),
//                     )
//                         .animate()
//                         .fadeIn(duration: 350.ms)
//                         .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
//                     SizedBox(height: Dimensions.paddingSizeDefault),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         });
//       }),
//     );
//   }
//
//   void _callback(bool isSuccess, String message, String orderID,
//       bool createAccount) async {
//     if (isSuccess) {
//       // ✅ Meta Tracking: Purchase event
//       String? orderId = Provider.of<CheckoutController>(context, listen: false)
//           .getFirstOrderId(orderID);
//       if (orderId != null) {
//         MetaTrackingService().logPurchase(
//           orderId: orderId,
//           amount: widget.totalOrderAmount + widget.shippingFee - widget.discount + widget.tax,
//           currency: Provider.of<SplashController>(context, listen: false)
//               .myCurrency?.code ?? 'SYP',
//           items: widget.cartList.map((cart) => {
//             'product_id': cart.productId?.toString(),
//             'product_name': cart.name,
//             'quantity': cart.quantity,
//             'price': cart.price,
//           }).toList(),
//         );
//       }
//
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         bool isLoggedIn =
//             Provider.of<AuthController>(context, listen: false).isLoggedIn();
//
//         if (isLoggedIn && orderId != null) {
//           RouterHelper.getOrderScreenRoute(
//               isBackButtonExist: true,
//               action: RouteAction.push,
//               fromPlaceOrder: true);
//         } else {
//           RouterHelper.getDashboardRoute(
//               action: RouteAction.pushReplacement, page: 'home');
//         }
//
//         Future.delayed(Duration(milliseconds: 300), () {
//           showModalBottomSheet(
//             isDismissible: false,
//             enableDrag: false,
//             context: Get.context!,
//             isScrollControlled: true,
//             backgroundColor: Colors.transparent,
//             shape: const RoundedRectangleBorder(
//               borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//             ),
//             builder: (context) {
//               return Container(
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).cardColor,
//                   borderRadius:
//                       const BorderRadius.vertical(top: Radius.circular(20)),
//                 ),
//                 child: OrderPlaceBottomSheetWidget(
//                   orderID: orderID,
//                   icon: Icons.check,
//                   title: getTranslated(
//                     createAccount
//                         ? 'order_placed_Account_Created'
//                         : 'order_placed',
//                     Get.context!,
//                   ),
//                   description: getTranslated('your_order_placed', Get.context!),
//                   isFailed: false,
//                 ),
//               );
//             },
//           );
//         });
//       });
//     } else {
//       showCustomSnackBarWidget(message, context,
//           snackBarType: SnackBarType.error);
//     }
//   }
// }

//
// ===========================================================================
//
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:syriapharmacy/features/address/controllers/address_controller.dart';
import 'package:syriapharmacy/features/cart/domain/models/cart_model.dart';
import 'package:syriapharmacy/features/checkout/controllers/checkout_controller.dart';
import 'package:syriapharmacy/features/checkout/widgets/checkout_condition_checkbox.dart';
import 'package:syriapharmacy/features/checkout/widgets/order_place_bottomsheet_widget.dart';
import 'package:syriapharmacy/features/profile/controllers/profile_contrroller.dart';
import 'package:syriapharmacy/features/shipping/controllers/shipping_controller.dart';
import 'package:syriapharmacy/helper/cart_healper.dart';
import 'package:syriapharmacy/helper/debounce_helper.dart';
import 'package:syriapharmacy/helper/price_converter.dart';
import 'package:syriapharmacy/helper/route_healper.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/main.dart';
import 'package:syriapharmacy/features/auth/controllers/auth_controller.dart';
import 'package:syriapharmacy/features/cart/controllers/cart_controller.dart';
import 'package:syriapharmacy/features/coupon/controllers/coupon_controller.dart';
import 'package:syriapharmacy/features/splash/controllers/splash_controller.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';
import 'package:syriapharmacy/utill/dimensions.dart';
import 'package:syriapharmacy/common/basewidget/amount_widget.dart';
import 'package:syriapharmacy/common/basewidget/animated_custom_dialog_widget.dart';
import 'package:syriapharmacy/common/basewidget/custom_app_bar_widget.dart';
import 'package:syriapharmacy/common/basewidget/custom_button_widget.dart';
import 'package:syriapharmacy/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:syriapharmacy/common/basewidget/custom_textfield_widget.dart';
import 'package:syriapharmacy/features/checkout/widgets/create_account_widget.dart';
import 'package:syriapharmacy/features/checkout/widgets/coupon_apply_widget.dart';
import 'package:syriapharmacy/features/checkout/widgets/wallet_payment_widget.dart';
import 'package:provider/provider.dart';

import '../../../helper/api_checker.dart';
import '../../../helper/country_code_helper.dart';
import '../../../helper/velidate_check.dart';
import '../../../services/meta_tracking_service.dart';
import '../../../utill/images.dart';
import '../../address/domain/models/address_model.dart';
import '../../auth/widgets/code_picker_widget.dart';
import '../../location/controllers/location_controller.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriapharmacy/common/basewidget/custom_image_widget.dart';
import 'package:syriapharmacy/features/auth/controllers/auth_controller.dart';
import 'package:syriapharmacy/features/checkout/controllers/checkout_controller.dart';
import 'package:syriapharmacy/features/checkout/widgets/change_amount_widget.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartModel> cartList;
  final bool fromProductDetails;
  final double totalOrderAmount;
  final double shippingFee;
  final double discount;
  final double tax;
  final int? sellerId;
  final bool onlyDigital;
  final bool hasPhysical;
  final int quantity;

  const CheckoutScreen(
      {super.key,
        required this.cartList,
        this.fromProductDetails = false,
        required this.discount,
        required this.tax,
        required this.totalOrderAmount,
        required this.shippingFee,
        this.sellerId,
        this.onlyDigital = false,
        required this.quantity,
        required this.hasPhysical});

  @override
  CheckoutScreenState createState() => CheckoutScreenState();
}

class CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey =
  GlobalKey<ScaffoldMessengerState>();
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> passwordFormKey = GlobalKey<FormState>();

  final FocusNode _orderNoteNode = FocusNode();
  final GlobalKey<CheckoutAddressSectionState> _addressKey =
  GlobalKey<CheckoutAddressSectionState>();
  final TextEditingController _changeAmountController = TextEditingController();
  bool _submitting = false;
  double _order = 0;
  double _tax = 0;
  late bool _billingAddress;
  double? _couponDiscount;
  double? _referralDiscount;

  DebounceHelper debounceHelper = DebounceHelper(milliseconds: 500);
  SplashController splashController =
  Provider.of<SplashController>(Get.context!, listen: false);

  @override
  void initState() {
    super.initState();
    Provider.of<AddressController>(context, listen: false).getAddressList();
    Provider.of<CheckoutController>(context, listen: false)
        .getReferralAmount('0');
    Provider.of<CouponController>(context, listen: false)
        .removePrevCouponData();
    Provider.of<CartController>(context, listen: false).getCartData(context);
    Provider.of<CheckoutController>(context, listen: false)
        .resetPaymentMethod();
    Provider.of<ShippingController>(context, listen: false)
        .getChosenShippingMethod(context);
    if (splashController.configModel != null &&
        splashController.configModel!.offlinePayment != null) {
      Provider.of<CheckoutController>(context, listen: false)
          .getOfflinePaymentList();
    }

    if (Provider.of<AuthController>(context, listen: false).isLoggedIn()) {
      Provider.of<CouponController>(context, listen: false)
          .getAvailableCouponList();
    }

    if (Provider.of<CheckoutController>(context, listen: false).isAcceptTerms) {
      Provider.of<CheckoutController>(context, listen: false)
          .toggleTermsCheck(isUpdate: false);
    }

    _billingAddress = Provider.of<SplashController>(Get.context!, listen: false)
        .configModel!
        .billingInputByCustomer ==
        1;
    Provider.of<CheckoutController>(context, listen: false).clearData();

    if (splashController.configModel?.systemTaxIncludeStatus != 1) {
      _tax = widget.tax;
    }

    // اختيار "الدفع عند الاستلام" افتراضياً ليقلّ عدد الخطوات
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final checkout = Provider.of<CheckoutController>(context, listen: false);
      if ((splashController.configModel?.cashOnDelivery ?? false) &&
          !widget.onlyDigital &&
          !checkout.isCODChecked) {
        checkout.setOfflineChecked('cod');
      }
    });
  }

  @override
  void dispose() {
    _changeAmountController.dispose();
    _orderNoteNode.dispose();
    super.dispose();
  }

  double _payable(BuildContext context) {
    final double coupon =
        Provider.of<CouponController>(context, listen: false).discount ?? 0;
    final double referral =
        Provider.of<CheckoutController>(context, listen: false)
            .referralAmount
            ?.amount ??
            0;
    return widget.totalOrderAmount +
        widget.discount +
        widget.shippingFee -
        widget.discount -
        referral -
        coupon +
        _tax;
  }

  // ============================================================
  // زر واحد: حفظ العنوان + اختيار الدفع + إرسال الطلب
  // ============================================================
  Future<void> _onConfirm() async {
    if (_submitting) return;
    final checkout = Provider.of<CheckoutController>(context, listen: false);
    final coupon = Provider.of<CouponController>(context, listen: false);
    final profile = Provider.of<ProfileController>(context, listen: false);
    final auth = Provider.of<AuthController>(context, listen: false);

    FocusScope.of(context).unfocus();

    // إنشاء حساب للضيف (اختياري)
    if (checkout.isCheckCreateAccount &&
        !(passwordFormKey.currentState?.validate() ?? false)) {
      return;
    }

    // طريقة الدفع
    final bool hasPayment = checkout.paymentMethodIndex != -1 ||
        checkout.isCODChecked ||
        checkout.isOfflineChecked ||
        checkout.isWalletChecked;
    if (!hasPayment) {
      showCustomSnackBarWidget('يرجى اختيار طريقة الدفع', Get.context!,
          snackBarType: SnackBarType.warning);
      return;
    }

    // العنوان (يتحقق من النموذج ويحفظه تلقائياً)
    setState(() => _submitting = true);
    String? addressId;
    try {
      addressId = await _addressKey.currentState?.submit();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
    if (addressId == null || !mounted) return;

    final String orderNote = checkout.orderNoteController.text.trim();
    final bool hasCoupon = coupon.discount != null && coupon.discount != 0;
    final String couponCode = hasCoupon ? coupon.couponCode : '';
    final String couponAmount = hasCoupon ? coupon.discount.toString() : '0';
    final double payable = _payable(context);

    if (checkout.isCODChecked) {
      checkout.onChangeCashChangesAmount(
          double.tryParse(_changeAmountController.text));
    } else {
      checkout.onChangeCashChangesAmount(null);
    }

    if (checkout.paymentMethodIndex != -1) {
      checkout.digitalPaymentPlaceOrder(
          orderNote: orderNote,
          customerId: auth.isLoggedIn()
              ? profile.userInfoModel?.id.toString()
              : auth.getGuestToken(),
          addressId: addressId,
          billingAddressId: addressId,
          couponCode: couponCode,
          couponDiscount: couponAmount,
          paymentMethod: checkout.selectedDigitalPaymentMethodName);
    } else if (checkout.isCODChecked && !widget.onlyDigital) {
      checkout.placeOrder(
          callback: _callback,
          addressID: addressId,
          couponCode: couponCode,
          couponAmount: couponAmount,
          billingAddressId: addressId,
          orderNote: orderNote);
    } else if (checkout.isOfflineChecked) {
      RouterHelper.getOfflinePaymentScreen(
          payableAmount: payable, callback: _callback);
    } else if (checkout.isWalletChecked) {
      final String capturedAddressId = addressId;
      showAnimatedDialog(
          context,
          WalletPaymentWidget(
              currentBalance: profile.balance ?? 0,
              orderAmount: payable,
              onTap: () {
                if ((profile.balance ?? 0) < payable) {
                  showCustomSnackBarWidget(
                      getTranslated('insufficient_balance', context), context,
                      snackBarType: SnackBarType.warning);
                } else {
                  Navigator.pop(context);
                  checkout.placeOrder(
                      callback: _callback,
                      wallet: true,
                      addressID: capturedAddressId,
                      couponCode: couponCode,
                      couponAmount: couponAmount,
                      billingAddressId: capturedAddressId,
                      orderNote: orderNote);
                }
              }),
          dismissible: false,
          willFlip: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    _order = widget.totalOrderAmount + widget.discount;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      bottomNavigationBar: Consumer<CheckoutController>(
          builder: (context, orderProvider, _) {
            // نعيد البناء عند تغيّر الكوبون/السلة لتحديث الإجمالي
            Provider.of<CouponController>(context);
            if (splashController.configModel?.systemTaxIncludeStatus != 1) {
              _tax = CartHelper().calculateVatTax(
                  Provider.of<CartController>(context).cartList);
            }
            final bool busy = orderProvider.isLoading || _submitting;
            return Container(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeLarge,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CheckoutConditionCheckBox(),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  busy
                      ? const SizedBox(
                      height: 50,
                      child: Center(
                          child: SizedBox(
                              width: 30,
                              height: 30,
                              child: CircularProgressIndicator())))
                      : CustomButton(
                    onTap: !orderProvider.isAcceptTerms ? null : _onConfirm,
                    buttonText:
                    'تأكيد الطلب  •  ${PriceConverter.convertPrice(context, _payable(context))}',
                  ),
                ],
              ),
            );
          }),
      appBar: CustomAppBar(title: getTranslated('checkout', context)),
      body: Consumer<AuthController>(builder: (context, authProvider, _) {
        return Consumer<CheckoutController>(
            builder: (context, orderProvider, _) {
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.all(0),
                      children: [
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        CheckoutAddressSection(key: _addressKey),
                        if (!Provider.of<AuthController>(context, listen: false)
                            .isLoggedIn())
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.paddingSizeDefault,
                                vertical: Dimensions.paddingSizeExtraSmall),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: CreateAccountWidget(formKey: passwordFormKey),
                            ),
                          ),
                        if (Provider.of<AuthController>(context, listen: false)
                            .isLoggedIn())
                          Padding(
                            padding: const EdgeInsets.only(
                                bottom: Dimensions.paddingSizeSmall),
                            child: CouponApplyWidget(
                              couponController: _controller,
                              orderAmount: _order,
                            ),
                          ),
                        CheckoutPaymentSection(
                          onlyDigital: widget.onlyDigital,
                          changeAmountController: _changeAmountController,
                        ),
                        SizedBox(height: Dimensions.paddingSizeSmall),
                        Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: Dimensions.paddingSizeDefault,
                              vertical: Dimensions.paddingSizeExtraSmall),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withValues(alpha: 0.08),
                                width: 1.2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(
                                    Dimensions.paddingSizeDefault),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .primaryColor
                                            .withValues(alpha: 0.08),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(Icons.receipt_long_rounded,
                                          color: Theme.of(context).primaryColor,
                                          size: 20),
                                    ),
                                    const SizedBox(
                                        width: Dimensions.paddingSizeSmall),
                                    Text(
                                      getTranslated('order_summary', context) ?? '',
                                      style: textBold.copyWith(
                                        fontSize: Dimensions.fontSizeLarge,
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1, thickness: 0.5),
                              Padding(
                                padding: const EdgeInsets.all(
                                    Dimensions.paddingSizeDefault),
                                child: Consumer<CheckoutController>(
                                  builder: (context, checkoutController, child) {
                                    _couponDiscount =
                                        Provider.of<CouponController>(context)
                                            .discount ??
                                            0;
                                    _referralDiscount =
                                        Provider.of<CheckoutController>(context)
                                            .referralAmount
                                            ?.amount ??
                                            0;
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        widget.quantity > 1
                                            ? AmountWidget(
                                          title:
                                          '${getTranslated('sub_total', context)} ${' (${widget.quantity} ${getTranslated('items', context)}) '}',
                                          amount: PriceConverter.convertPrice(
                                              context, _order),
                                        )
                                            : AmountWidget(
                                          title:
                                          '${getTranslated('sub_total', context)} ${'(${widget.quantity} ${getTranslated('item', context)})'}',
                                          amount: PriceConverter.convertPrice(
                                              context, _order),
                                        ),
                                        AmountWidget(
                                          title: getTranslated(
                                              'shipping_fee', context),
                                          amount: PriceConverter.convertPrice(
                                              context, widget.shippingFee),
                                        ),
                                        AmountWidget(
                                          title: getTranslated('discount', context),
                                          amount: PriceConverter.convertPrice(
                                              context, widget.discount),
                                        ),
                                        AmountWidget(
                                          title: getTranslated(
                                              'coupon_voucher', context),
                                          amount: PriceConverter.convertPrice(
                                              context, _couponDiscount),
                                        ),
                                        if (splashController.configModel
                                            ?.systemTaxIncludeStatus !=
                                            1)
                                          AmountWidget(
                                            title: getTranslated('tax', context),
                                            amount: PriceConverter.convertPrice(
                                                context, _tax),
                                          ),
                                        if ((_referralDiscount ?? 0) > 0)
                                          AmountWidget(
                                            title: getTranslated(
                                                'referral_discount', context),
                                            amount: PriceConverter.convertPrice(
                                                context, _referralDiscount),
                                          ),
                                        const Divider(
                                            height: Dimensions.paddingSizeDefault,
                                            thickness: 0.5),
                                        Container(
                                          padding: const EdgeInsets.all(
                                              Dimensions.paddingSizeSmall),
                                          decoration: BoxDecoration(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                                color: Theme.of(context)
                                                    .primaryColor
                                                    .withValues(alpha: 0.1),
                                                width: 1),
                                          ),
                                          child: AmountWidget(
                                            fontSize: Dimensions.fontSizeLarge,
                                            isTitleBlack: true,
                                            title:
                                            '${getTranslated('total_payable', context)} ${Provider.of<SplashController>(Get.context!, listen: false).configModel?.systemTaxIncludeStatus == 1 ? getTranslated('inc_vat_tax', context) : ''} ',
                                            amount: PriceConverter.convertPrice(
                                              context,
                                              (_order +
                                                  widget.shippingFee -
                                                  (_referralDiscount ?? 0) -
                                                  widget.discount -
                                                  _couponDiscount! +
                                                  _tax),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 350.ms)
                            .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                        Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: Dimensions.paddingSizeDefault,
                              vertical: Dimensions.paddingSizeExtraSmall),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withValues(alpha: 0.08),
                                width: 1.2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(
                                    Dimensions.paddingSizeDefault),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .primaryColor
                                            .withValues(alpha: 0.08),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(Icons.note_alt_outlined,
                                          color: Theme.of(context).primaryColor,
                                          size: 20),
                                    ),
                                    const SizedBox(
                                        width: Dimensions.paddingSizeSmall),
                                    Text(
                                      '${getTranslated('order_note', context)}',
                                      style: textBold.copyWith(
                                        fontSize: Dimensions.fontSizeLarge,
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1, thickness: 0.5),
                              Padding(
                                padding: const EdgeInsets.all(
                                    Dimensions.paddingSizeDefault),
                                child: CustomTextFieldWidget(
                                  hintText: getTranslated('enter_note', context),
                                  inputType: TextInputType.multiline,
                                  inputAction: TextInputAction.done,
                                  maxLines: 3,
                                  focusNode: _orderNoteNode,
                                  controller: orderProvider.orderNoteController,
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 350.ms)
                            .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                        SizedBox(height: Dimensions.paddingSizeDefault),
                      ],
                    ),
                  ),
                ],
              );
            });
      }),
    );
  }

  void _callback(bool isSuccess, String message, String orderID,
      bool createAccount) async {
    if (isSuccess) {
      // ✅ Meta Tracking: Purchase event
      String? orderId = Provider.of<CheckoutController>(context, listen: false)
          .getFirstOrderId(orderID);
      if (orderId != null) {
        MetaTrackingService().logPurchase(
          orderId: orderId,
          amount: widget.totalOrderAmount + widget.shippingFee - widget.discount + widget.tax,
          currency: Provider.of<SplashController>(context, listen: false)
              .myCurrency?.code ?? 'SYP',
          items: widget.cartList.map((cart) => {
            'product_id': cart.productId?.toString(),
            'product_name': cart.name,
            'quantity': cart.quantity,
            'price': cart.price,
          }).toList(),
        );
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        bool isLoggedIn =
        Provider.of<AuthController>(context, listen: false).isLoggedIn();

        if (isLoggedIn && orderId != null) {
          RouterHelper.getOrderScreenRoute(
              isBackButtonExist: true,
              action: RouteAction.push,
              fromPlaceOrder: true);
        } else {
          RouterHelper.getDashboardRoute(
              action: RouteAction.pushReplacement, page: 'home');
        }

        Future.delayed(Duration(milliseconds: 300), () {
          showModalBottomSheet(
            isDismissible: false,
            enableDrag: false,
            context: Get.context!,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: OrderPlaceBottomSheetWidget(
                  orderID: orderID,
                  icon: Icons.check,
                  title: getTranslated(
                    createAccount
                        ? 'order_placed_Account_Created'
                        : 'order_placed',
                    Get.context!,
                  ),
                  description: getTranslated('your_order_placed', Get.context!),
                  isFailed: false,
                ),
              );
            },
          );
        });
      });
    } else {
      showCustomSnackBarWidget(message, context,
          snackBarType: SnackBarType.error);
    }
  }
}




/// قسم "عنوان التوصيل" داخل صفحة إتمام الشراء.
/// - إن لم يكن للمستخدم عنوان محفوظ: يظهر نموذج مباشر (الاسم، الهاتف، البريد، الدولة، المدينة، الشارع).
/// - إن كان لديه عناوين: يظهر العنوان المختار مع زر "تغيير" و"عنوان جديد".
/// يتم حفظ العنوان تلقائياً عند الضغط على "تأكيد الطلب" عبر [submit].
class CheckoutAddressSection extends StatefulWidget {
  const CheckoutAddressSection({super.key});

  @override
  State<CheckoutAddressSection> createState() => CheckoutAddressSectionState();
}

class CheckoutAddressSectionState extends State<CheckoutAddressSection> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _lastName = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _country = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _street = TextEditingController();

  final FocusNode _firstNode = FocusNode();
  final FocusNode _lastNode = FocusNode();
  final FocusNode _phoneNode = FocusNode();
  final FocusNode _emailNode = FocusNode();
  final FocusNode _cityNode = FocusNode();
  final FocusNode _streetNode = FocusNode();

  bool _loaded = false;
  bool _useSaved = false;
  String? _savedSignature;
  String? _savedId;

  @override
  void initState() {
    super.initState();
    final splash = Provider.of<SplashController>(context, listen: false);
    final auth = Provider.of<AuthController>(context, listen: false);
    final addr = Provider.of<AddressController>(context, listen: false);

    final CountryCode cc =
    CountryCode.fromCountryCode(splash.configModel?.countryCode ?? 'IQ');
    auth.setCountryCode(cc.dialCode ?? '+964', notify: false);
    _country.text = cc.name ?? '';

    addr.getAddressType();
    if (splash.configModel?.deliveryCountryRestriction == 1) {
      addr.getRestrictedDeliveryCountryList();
    }

    final user = Provider.of<ProfileController>(context, listen: false)
        .userInfoModel;
    if (user != null) {
      _firstName.text = user.fName ?? '';
      _lastName.text = user.lName ?? '';
      _email.text = user.email ?? '';
      try {
        final String phone = user.phone ?? '';
        final String? code = CountryCodeHelper.getCountryCode(phone);
        if (code != null) {
          auth.setCountryCode(code, notify: false);
          _phone.text = CountryCodeHelper.extractPhoneNumber(code, phone);
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    _country.dispose();
    _city.dispose();
    _street.dispose();
    _firstNode.dispose();
    _lastNode.dispose();
    _phoneNode.dispose();
    _emailNode.dispose();
    _cityNode.dispose();
    _streetNode.dispose();
    super.dispose();
  }

  // ============================================================
  // يستدعيها زر "تأكيد الطلب": تتحقق من البيانات، تحفظ العنوان، وتعيد id
  // ============================================================
  Future<String?> submit() async {
    final checkout = Provider.of<CheckoutController>(context, listen: false);
    final addr = Provider.of<AddressController>(context, listen: false);
    final auth = Provider.of<AuthController>(context, listen: false);
    final List<AddressModel> list = addr.addressList ?? [];

    // 1) استخدام عنوان محفوظ
    if (_useSaved && list.isNotEmpty) {
      final int? i = checkout.addressIndex;
      if (i == null || i < 0 || i >= list.length) {
        showCustomSnackBarWidget('يرجى اختيار عنوان التوصيل', Get.context!,
            snackBarType: SnackBarType.warning);
        return null;
      }
      return list[i].id.toString();
    }

    // 2) عنوان جديد من النموذج
    if (!(_formKey.currentState?.validate() ?? false)) {
      return null;
    }

    final String phone = '${auth.countryDialCode}${_phone.text.trim()}';
    final String fullName =
    '${_firstName.text.trim()} ${_lastName.text.trim()}'.trim();
    final String signature =
        '$fullName|$phone|${_email.text.trim()}|${_country.text}|${_city.text.trim()}|${_street.text.trim()}';

    // نفس البيانات تم حفظها سابقاً (المستخدم ضغط تأكيد مرتين) => لا نكرر العنوان
    if (_savedId != null && _savedSignature == signature) {
      return _savedId;
    }

    final types = addr.addressTypeList;
    final String addressType = types.isNotEmpty
        ? types[addr.selectAddressIndex.clamp(0, types.length - 1)].title
        : 'Home';
    final position =
        Provider.of<LocationController>(context, listen: false).position;

    final AddressModel model = AddressModel(
      addressType: addressType,
      contactPersonName: fullName,
      phone: phone,
      email: _email.text.trim(),
      city: _city.text.trim(),
      zip: '',
      country: _country.text.trim(),
      guestId: auth.getGuestToken(),
      isBilling: false,
      address: _street.text.trim(),
      latitude: position.latitude.toString(),
      longitude: position.longitude.toString(),
    );

    final response = await addr.addressServiceInterface.add(model);
    if (response.response == null || response.response!.statusCode != 200) {
      ApiChecker.checkApi(response);
      return null;
    }

    final List<AddressModel>? newList = await addr.getAddressList();
    if (newList == null || newList.isEmpty) return null;

    // أحدث عنوان = أكبر id
    int bestIndex = 0;
    for (int i = 0; i < newList.length; i++) {
      if ((newList[i].id ?? 0) > (newList[bestIndex].id ?? 0)) bestIndex = i;
    }
    checkout.setAddressIndex(bestIndex);

    _savedSignature = signature;
    _savedId = newList[bestIndex].id.toString();
    return _savedId;
  }

  @override
  Widget build(BuildContext context) {
    final bool isGuest =
    !Provider.of<AuthController>(context, listen: false).isLoggedIn();

    return Consumer<AddressController>(builder: (context, addr, _) {
      final List<AddressModel>? list = addr.addressList;

      // أول تحميل للعناوين: اختر الوضع المناسب تلقائياً
      if (list != null && !_loaded) {
        _loaded = true;
        _useSaved = list.isNotEmpty;
        if (list.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final c = Provider.of<CheckoutController>(context, listen: false);
            if (c.addressIndex == null) c.setAddressIndex(0);
          });
        }
      }

      final bool hasSaved = list != null && list.isNotEmpty;
      final bool showSaved = _useSaved && hasSaved;

      Widget body;
      if (list == null && !_loaded) {
        body = const Padding(
          padding: EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Center(
              child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.5))),
        );
      } else if (showSaved) {
        body = _savedView(context, list, isGuest);
      } else {
        body = _formView(context, isGuest, hasSaved);
      }

      return CheckoutSectionCard(
        step: 1,
        title: 'معلومات التوصيل',
        child: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: body,
        ),
      );
    });
  }

  // ============================================================
  // عرض العنوان المحفوظ
  // ============================================================
  Widget _savedView(
      BuildContext context, List<AddressModel> list, bool isGuest) {
    final Color primary = Theme.of(context).primaryColor;
    return Consumer<CheckoutController>(builder: (context, checkout, _) {
      final int? i = checkout.addressIndex;
      final bool valid = i != null && i >= 0 && i < list.length;
      final AddressModel? a = valid ? list[i] : null;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (a != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: primary.withValues(alpha: 0.04),
                border: Border.all(color: primary.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _line(context, Icons.person_outline_rounded,
                      a.contactPersonName ?? '', bold: true),
                  const SizedBox(height: 6),
                  _line(context, Icons.phone_outlined, a.phone ?? ''),
                  const SizedBox(height: 6),
                  _line(
                      context,
                      Icons.location_on_outlined,
                      [a.address, a.city, a.country]
                          .where((e) => e != null && e.trim().isNotEmpty)
                          .join('، ')),
                ],
              ),
            )
          else
            Text('اختر عنواناً للتوصيل',
                style: textRegular.copyWith(color: Theme.of(context).hintColor)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => RouterHelper.getSavedAddressListRoute(
                      fromGuest: isGuest),
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                  label: const Text('تغيير العنوان'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primary,
                    side: BorderSide(color: primary.withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _useSaved = false),
                  icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                  label: const Text('عنوان جديد'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primary,
                    side: BorderSide(color: primary.withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _line(BuildContext context, IconData icon, String text,
      {bool bold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).primaryColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: (bold ? textBold : textMedium).copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // نموذج عنوان جديد
  // ============================================================
  Widget _formView(BuildContext context, bool isGuest, bool hasSaved) {
    final splash = Provider.of<SplashController>(context, listen: false);
    final bool restricted = splash.configModel?.deliveryCountryRestriction == 1;
    const double gap = Dimensions.paddingSizeDefaultAddress;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasSaved)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () => setState(() => _useSaved = true),
                icon: const Icon(Icons.bookmark_border_rounded, size: 18),
                label: const Text('استخدام عنوان محفوظ'),
              ),
            ),
          CustomTextFieldWidget(
            required: true,
            prefixIcon: Images.user,
            labelText: 'الاسم الأول',
            hintText: 'الاسم الأول',
            inputType: TextInputType.name,
            controller: _firstName,
            focusNode: _firstNode,
            nextFocus: _lastNode,
            inputAction: TextInputAction.next,
            capitalization: TextCapitalization.words,
            validator: (v) => ValidateCheck.validateEmptyText(
                v, 'contact_person_name_is_required'),
          ),
          const SizedBox(height: gap),
          CustomTextFieldWidget(
            prefixIcon: Images.user,
            labelText: 'اسم العائلة',
            hintText: 'اسم العائلة',
            inputType: TextInputType.name,
            controller: _lastName,
            focusNode: _lastNode,
            nextFocus: _phoneNode,
            inputAction: TextInputAction.next,
            capitalization: TextCapitalization.words,
          ),
          const SizedBox(height: gap),
          Consumer<AuthController>(builder: (context, authProvider, _) {
            return CustomTextFieldWidget(
              required: true,
              labelText: 'رقم الهاتف',
              hintText: 'رقم الهاتف',
              controller: _phone,
              focusNode: _phoneNode,
              nextFocus: isGuest ? _emailNode : _cityNode,
              showCodePicker: true,
              countryDialCode: authProvider.countryDialCode,
              onCountryChanged: (CountryCode countryCode) {
                authProvider.countryDialCode = countryCode.dialCode!;
                authProvider.setCountryCode(countryCode.dialCode!);
              },
              isAmount: true,
              validator: (v) =>
                  ValidateCheck.validateEmptyText(v, 'phone_must_be_required'),
              inputAction: TextInputAction.next,
              inputType: TextInputType.phone,
            );
          }),
          if (isGuest) ...[
            const SizedBox(height: gap),
            CustomTextFieldWidget(
              required: true,
              prefixIcon: Images.email,
              labelText: 'البريد الإلكتروني',
              hintText: 'example@mail.com',
              inputType: TextInputType.emailAddress,
              controller: _email,
              focusNode: _emailNode,
              nextFocus: _cityNode,
              inputAction: TextInputAction.next,
              validator: (v) => ValidateCheck.validateEmail(v),
            ),
          ],
          const SizedBox(height: gap),
          _countryField(context, restricted),
          const SizedBox(height: gap),
          CustomTextFieldWidget(
            required: true,
            prefixIcon: Images.city,
            labelText: 'المدينة',
            hintText: 'المدينة',
            inputType: TextInputType.streetAddress,
            controller: _city,
            focusNode: _cityNode,
            nextFocus: _streetNode,
            inputAction: TextInputAction.next,
            validator: (v) =>
                ValidateCheck.validateEmptyText(v, 'city_is_required'),
          ),
          const SizedBox(height: gap),
          CustomTextFieldWidget(
            required: true,
            prefixIcon: Images.address,
            labelText: 'المنطقة / الشارع / أقرب نقطة دالة',
            hintText: 'المنطقة، الشارع، أقرب نقطة دالة',
            inputType: TextInputType.streetAddress,
            controller: _street,
            focusNode: _streetNode,
            inputAction: TextInputAction.done,
            validator: (v) =>
                ValidateCheck.validateEmptyText(v, 'address_is_required'),
          ),
        ],
      ),
    );
  }

  Widget _countryField(BuildContext context, bool restricted) {
    final Color border = Theme.of(context).hintColor.withValues(alpha: 0.5);

    if (restricted) {
      return Consumer<AddressController>(builder: (context, addr, _) {
        final List<String> countries = addr.restrictedCountryList;
        if (countries.isEmpty) return const SizedBox();
        if (!countries.contains(_country.text)) {
          _country.text = countries.first;
        }
        return DropdownButtonFormField<String>(
          value: _country.text,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'الدولة',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          items: countries
              .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
              .toList(),
          onChanged: (v) {
            if (v != null) _country.text = v;
          },
        );
      });
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
        color: Theme.of(context).cardColor,
        border: Border.all(color: border),
      ),
      child: CodePickerWidget(
        fromCountryList: true,
        padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall),
        flagWidth: 25,
        onChanged: (val) => _country.text = val.name ?? _country.text,
        initialSelection: _country.text,
        showDropDownButton: true,
        showCountryOnly: true,
        showOnlyCountryWhenClosed: true,
        showFlagDialog: true,
        hideMainText: false,
        showFlagMain: false,
        dialogBackgroundColor: Theme.of(context).cardColor,
        textStyle: textRegular.copyWith(
          fontSize: Dimensions.fontSizeLarge,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
        dialogTextStyle: textRegular.copyWith(
          fontSize: Dimensions.fontSizeDefault,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }
}


/// قسم "طريقة الدفع" مباشرة داخل الصفحة (بدون نافذة منبثقة).
class CheckoutPaymentSection extends StatelessWidget {
  final bool onlyDigital;
  final TextEditingController changeAmountController;

  const CheckoutPaymentSection({
    super.key,
    required this.onlyDigital,
    required this.changeAmountController,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CheckoutController>(builder: (context, checkout, _) {
      return Consumer<SplashController>(builder: (context, splash, _) {
        final config = splash.configModel;
        final bool isLoggedIn =
        Provider.of<AuthController>(context, listen: false).isLoggedIn();

        final List<Widget> tiles = [];

        // ---------- الدفع عند الاستلام ----------
        if ((config?.cashOnDelivery ?? false) && !onlyDigital) {
          tiles.add(_tile(
            context,
            selected: checkout.isCODChecked,
            icon: Icons.payments_outlined,
            title: getTranslated('cash_on_delivery', context) ?? 'الدفع عند الاستلام',
            subtitle: 'ادفع نقداً عند وصول الطلب',
            onTap: () {
              if (!checkout.isCODChecked) checkout.setOfflineChecked('cod');
            },
          ));
          if (checkout.isCODChecked) {
            tiles.add(ChangeAmountWidget(
                changeAmountTextController: changeAmountController));
          }
        }

        // ---------- المحفظة ----------
        if (config?.walletStatus == 1 && isLoggedIn) {
          tiles.add(_tile(
            context,
            selected: checkout.isWalletChecked,
            icon: Icons.account_balance_wallet_outlined,
            title: getTranslated('pay_via_wallet', context) ?? 'الدفع من المحفظة',
            onTap: () {
              if (!checkout.isWalletChecked) checkout.setOfflineChecked('wallet');
            },
          ));
        }

        // ---------- الدفع الإلكتروني ----------
        if ((config?.digitalPayment ?? false) &&
            (config?.paymentMethods?.isNotEmpty ?? false)) {
          for (int i = 0; i < config!.paymentMethods!.length; i++) {
            final m = config.paymentMethods![i];
            tiles.add(_tile(
              context,
              selected: checkout.paymentMethodIndex == i,
              imageUrl:
              '${config.paymentMethodImagePath}/${m.additionalDatas?.gatewayImage ?? ''}',
              title: m.additionalDatas?.gatewayTitle ?? '',
              onTap: () =>
                  checkout.setDigitalPaymentMethodName(i, m.keyName ?? ''),
            ));
          }
        }

        // ---------- الدفع الأوفلاين ----------
        if (config?.offlinePayment != null &&
            (checkout.offlinePaymentModel?.offlineMethods?.isNotEmpty ?? false)) {
          tiles.add(_tile(
            context,
            selected: checkout.isOfflineChecked,
            icon: Icons.receipt_long_outlined,
            title: getTranslated('offline_payment', context) ?? 'دفع يدوي (تحويل)',
            onTap: () {
              if (!checkout.isOfflineChecked) checkout.setOfflineChecked('offline');
            },
          ));
        }

        return CheckoutSectionCard(
          step: 2,
          title: getTranslated('payment_method', context) ?? 'طريقة الدفع',
          child: tiles.isEmpty
              ? Text('لا توجد طرق دفع متاحة حالياً',
              style: textRegular.copyWith(color: Theme.of(context).hintColor))
              : Column(
            children: [
              for (int i = 0; i < tiles.length; i++) ...[
                tiles[i],
                if (i != tiles.length - 1)
                  const SizedBox(height: Dimensions.paddingSizeSmall),
              ]
            ],
          ),
        );
      });
    });
  }

  Widget _tile(
      BuildContext context, {
        required bool selected,
        required String title,
        required VoidCallback onTap,
        IconData? icon,
        String? imageUrl,
        String? subtitle,
      }) {
    final Color primary = Theme.of(context).primaryColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? primary.withValues(alpha: 0.06) : Colors.transparent,
          border: Border.all(
            color: selected
                ? primary
                : Theme.of(context).hintColor.withValues(alpha: 0.25),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            if (imageUrl != null)
              Container(
                width: 50,
                height: 35,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
                ),
                child: CustomImageWidget(image: imageUrl, fit: BoxFit.contain),
              )
            else
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(icon, color: primary, size: 20),
              ),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: textBold.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: Theme.of(context).textTheme.bodyLarge?.color)),
                  if (subtitle != null)
                    Text(subtitle,
                        style: textRegular.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: Theme.of(context).hintColor)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              color: selected ? primary : Theme.of(context).hintColor,
            ),
          ],
        ),
      ),
    );
  }
}


/// بطاقة قسم مرقّمة (1، 2، 3) لتوضيح خطوات إتمام الشراء في صفحة واحدة.
class CheckoutSectionCard extends StatelessWidget {
  final int step;
  final String title;
  final Widget child;
  final Widget? trailing;

  const CheckoutSectionCard({
    super.key,
    required this.step,
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
          vertical: Dimensions.paddingSizeExtraSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withValues(alpha: 0.08), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: primary, shape: BoxShape.circle),
                  child: Text('$step',
                      style: textBold.copyWith(color: Colors.white, fontSize: 13)),
                ),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(
                  child: Text(
                    title,
                    style: textBold.copyWith(
                      fontSize: Dimensions.fontSizeLarge,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
          const Divider(height: 1, thickness: 0.5),
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: child,
          ),
        ],
      ),
    );
  }
}