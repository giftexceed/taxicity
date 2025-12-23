import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/controller/wallet_controller.dart';
import 'package:taxicity/model/intercity_order_model.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/model/wallet_transaction_model.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/button_them.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:taxicity/ui/intercityOrders/intercity_complete_order_screen.dart';
import 'package:taxicity/ui/orders/complete_order_screen.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pay_with_paystack/pay_with_paystack.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    final color = Globals.getInvertedColor();

    return GetX<WalletController>(
      init: WalletController(),
      builder: (controller) {
        return Scaffold(
          body: controller.isLoading.value
              ? Constant.loader()
              : SafeArea(
                  child: Column(
                    children: [
                      Container(
                        height: Responsive.width(28, context),
                        width: Responsive.width(100, context),
                        color: AppColors.primary,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Total Balance".tr,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      Constant.amountShow(
                                        amount: controller
                                            .userModel.value.walletAmount
                                            .toString(),
                                      ),
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 24,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Transform.translate(
                                offset: const Offset(0, -22),
                                child: ButtonThem.roundButton(
                                  context,
                                  title: "Topup Wallet".tr,
                                  btnColor: Colors.white,
                                  txtColor: AppColors.primary,
                                  btnWidthRatio: 0.40,
                                  btnHeight: 40,
                                  onPress: () async {
                                    paymentMethodDialog(context, controller);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Transform.translate(
                          offset: const Offset(0, -22),
                          child: Container(
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(25),
                                topRight: Radius.circular(25),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: controller.transactionList.isEmpty
                                  ? Center(
                                      child: Text(
                                        "No transactions found".tr,
                                        style: headerMedium(context),
                                      ),
                                    )
                                  : ListView.builder(
                                      itemCount:
                                          controller.transactionList.length,
                                      itemBuilder: (context, index) {
                                        WalletTransactionModel
                                            walletTransactionModel =
                                            controller.transactionList[index];
                                        return Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: InkWell(
                                            onTap: () async {
                                              if (walletTransactionModel
                                                      .orderType ==
                                                  "city") {
                                                await FireStoreUtils.getOrder(
                                                  walletTransactionModel
                                                      .transactionId
                                                      .toString(),
                                                ).then((value) {
                                                  if (value != null) {
                                                    OrderModel orderModel =
                                                        value;
                                                    Get.to(
                                                      const CompleteOrderScreen(),
                                                      arguments: {
                                                        "orderModel":
                                                            orderModel,
                                                      },
                                                    );
                                                  }
                                                });
                                              } else if (walletTransactionModel
                                                      .orderType ==
                                                  "intercity") {
                                                await FireStoreUtils
                                                    .getInterCityOrder(
                                                  walletTransactionModel
                                                      .transactionId
                                                      .toString(),
                                                ).then((value) {
                                                  if (value != null) {
                                                    InterCityOrderModel
                                                        orderModel = value;
                                                    Get.to(
                                                      const IntercityCompleteOrderScreen(),
                                                      arguments: {
                                                        "orderModel":
                                                            orderModel,
                                                      },
                                                    );
                                                  }
                                                });
                                              } else {
                                                showTransactionDetails(
                                                  context: context,
                                                  walletTransactionModel:
                                                      walletTransactionModel,
                                                );
                                              }
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: color == AppColors.white
                                                    ? AppColors
                                                        .darkContainerBackground
                                                    : AppColors
                                                        .containerBackground,
                                                borderRadius:
                                                    const BorderRadius.all(
                                                  Radius.circular(10),
                                                ),
                                                border: Border.all(
                                                  color: color ==
                                                          AppColors.white
                                                      ? AppColors
                                                          .darkContainerBorder
                                                      : AppColors
                                                          .containerBorder,
                                                  width: 0.5,
                                                ),
                                                boxShadow: color ==
                                                        AppColors.white
                                                    ? null
                                                    : [
                                                        BoxShadow(
                                                          color: Colors.black
                                                              .withOpacity(
                                                            0.10,
                                                          ),
                                                          blurRadius: 5,
                                                          offset: const Offset(
                                                            0,
                                                            4,
                                                          ), // changes position of shadow
                                                        ),
                                                      ],
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  8.0,
                                                ),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        color:
                                                            AppColors.lightGray,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          50,
                                                        ),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(
                                                          12.0,
                                                        ),
                                                        child: SvgPicture.asset(
                                                          'assets/icons/ic_wallet.svg',
                                                          width: 24,
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Expanded(
                                                                child: Text(
                                                                  Constant
                                                                      .dateFormatTimestamp(
                                                                    walletTransactionModel
                                                                        .createdDate,
                                                                  ),
                                                                  style: GoogleFonts
                                                                      .poppins(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                                ),
                                                              ),
                                                              Text(
                                                                "${Constant.IsNegative(double.parse(walletTransactionModel.amount.toString())) ? "(-" : "+"}${Constant.amountShow(amount: walletTransactionModel.amount.toString().replaceAll("-", ""))}${Constant.IsNegative(double.parse(walletTransactionModel.amount.toString())) ? ")" : ""}",
                                                                style:
                                                                    GoogleFonts
                                                                        .poppins(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: Constant
                                                                          .IsNegative(
                                                                    double
                                                                        .parse(
                                                                      walletTransactionModel
                                                                          .amount
                                                                          .toString(),
                                                                    ),
                                                                  )
                                                                      ? Colors
                                                                          .red
                                                                      : Colors
                                                                          .green,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          Row(
                                                            children: [
                                                              Expanded(
                                                                child: Text(
                                                                  walletTransactionModel
                                                                      .note
                                                                      .toString(),
                                                                  style: GoogleFonts
                                                                      .poppins(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                              ),
                                                              Text(
                                                                walletTransactionModel
                                                                    .paymentType
                                                                    .toString()
                                                                    .toUpperCase(),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  void paymentMethodDialog(BuildContext context, controller) {
    final amountController = TextEditingController();
    final size = MediaQuery.of(context).size;
    final color = Globals.getColor();
    final formKey = GlobalKey<FormState>();
    final user = ref.watch(userProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Form(
              key: formKey,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Add Money',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 15),

                    /// Amount Input
                    TextFormField(
                      controller: amountController,
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Amount is required';
                        }
                        final number = num.tryParse(value);
                        if (number == null || number < 500) {
                          return 'Enter a valid amount above 500';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Enter amount',
                        border: const OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.grey,
                            width: 1.5,
                          ),
                        ),
                        prefixIcon: Image.asset(
                          'assets/icons/naira.png',
                          height: 20,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.grey,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// Paystack Preview
                    Container(
                      width: size.width * 0.9,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(10),
                          child: Image.asset(
                            'assets/images/card.png',
                            height: size.height * 0.025,
                          ),
                        ),
                        title: Text(
                          'Paystack',
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '0000 **** **** 1234',
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        trailing: Icon(
                          Icons.card_membership,
                          size: size.height * 0.015,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    /// Proceed Button
                    AppButton(
                      text: 'Top up securely',
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;

                        final amount = double.tryParse(amountController.text);

                        Navigator.pop(context);

                        PayWithPayStack().now(
                          context: context,
                          secretKey: '', // Replace with env var
                          customerEmail: user?.email ?? '',
                          reference: '${DateTime.now().microsecondsSinceEpoch}',
                          currency: "NGN",
                          amount: amount ?? 0.0,
                          callbackUrl: '',
                          transactionCompleted: (data) {},
                          transactionNotCompleted: (data) {
                            CoreUtils.showSnackbar(
                              context: context,
                              message: 'An error occurred. Please try again.',
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  showTransactionDetails({
    required BuildContext context,
    required WalletTransactionModel walletTransactionModel,
  }) {
    final color = Globals.getColor;
    return showModalBottomSheet(
      elevation: 5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: Text(
                        "Transaction Details".tr,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: color == AppColors.white
                            ? AppColors.darkContainerBackground
                            : AppColors.containerBackground,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(10),
                        ),
                        border: Border.all(
                          color: color == AppColors.white
                              ? AppColors.darkContainerBorder
                              : AppColors.containerBorder,
                          width: 0.5,
                        ),
                        boxShadow: color == AppColors.white
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.10),
                                  blurRadius: 5,
                                  offset: const Offset(
                                    0,
                                    4,
                                  ), // changes position of shadow
                                ),
                              ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Transaction ID".tr,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "#${walletTransactionModel.transactionId!.toUpperCase()}",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: color == AppColors.white
                            ? AppColors.darkContainerBackground
                            : AppColors.containerBackground,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(10),
                        ),
                        border: Border.all(
                          color: color == AppColors.white
                              ? AppColors.darkContainerBorder
                              : AppColors.containerBorder,
                          width: 0.5,
                        ),
                        boxShadow: color == AppColors.white
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.10),
                                  blurRadius: 5,
                                  offset: const Offset(
                                    0,
                                    4,
                                  ), // changes position of shadow
                                ),
                              ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Payment Details".tr,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Opacity(
                                          opacity: 0.7,
                                          child: Text(
                                            "Pay Via".tr,
                                            style: GoogleFonts.poppins(
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          " ${walletTransactionModel.paymentType}",
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Divider(),
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Date in UTC Format".tr,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Opacity(
                                        opacity: 0.7,
                                        child: Text(
                                          DateFormat('KK:mm:ss a, dd MMM yyyy')
                                              .format(
                                                walletTransactionModel
                                                    .createdDate!
                                                    .toDate(),
                                              )
                                              .toUpperCase(),
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
