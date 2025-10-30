import 'dart:io';
import 'dart:convert';

// ==============================
//  Models (Product, Customer)
// ==============================

class Product {
  String name;
  double price;
  int quantity;

  Product(this.name, this.price, this.quantity);

  double get totalPerItem => price * quantity;

  @override
  String toString() {
    return 'Product: $name | Price: \$${price.toStringAsFixed(2)} | Quantity: $quantity | Total: \$${totalPerItem.toStringAsFixed(2)}';
  }
}

class Customer {
  String name;
  String phone;

  Customer(this.name, this.phone);

  @override
  String toString() {
    return 'Customer: $name | Phone: $phone';
  }
}

// ==============================
//  Invoice Logic
// ==============================

class Invoice {
  List<Product> products = [];
  Customer? customer;
  double taxRate = 0.14;
  double discount = 0.0;
  DateTime date = DateTime.now();

  void addProduct(Product product) {
    products.add(product);
  }

  double get subtotal => products.fold(0, (sum, product) => sum + product.totalPerItem);
  double get taxAmount => subtotal * taxRate;
  double get discountAmount => subtotal * discount;
  double get finalTotal => subtotal + taxAmount - discountAmount;

  void displaySummary() {
    print('\n' + '=' * 55);
    print('🧾 INVOICE SUMMARY');
    print('=' * 55);

    print('Date: ${date.toLocal()}');
    if (customer != null) {
      print(customer.toString());
      print('-' * 55);
    }

    if (products.isEmpty) {
      print('❌ No products in this invoice.');
      print('=' * 55);
      return;
    }

    print('Products in Invoice:');
    for (int i = 0; i < products.length; i++) {
      print(' ${i + 1}. ${products[i]}');
    }

    print('-' * 55);
    print('Subtotal: \$${subtotal.toStringAsFixed(2)}');
    print('Tax (${(taxRate * 100).round()}%): \$${taxAmount.toStringAsFixed(2)}');
    if (discount > 0) {
      print('Discount (${(discount * 100).round()}%): -\$${discountAmount.toStringAsFixed(2)}');
    }
    print('Final Total: \$${finalTotal.toStringAsFixed(2)}');
    print('=' * 55);
  }
}

// ==============================
//  Main System
// ==============================

class InvoiceManagementSystem {
  List<Product> products = [];
  List<Invoice> invoices = [];
  Invoice? currentInvoice;

  void run() {
    print('🚀 Welcome to Invoice Management System!');

    while (true) {
      _displayMenu();
      var choice = _getUserInput('Enter your choice: ');

      switch (choice) {
        case '1':
          _addProduct();
          break;
        case '2':
          _viewProducts();
          break;
        case '3':
          _createInvoice();
          break;
        case '4':
          _showInvoiceSummary();
          break;
        case '5':
          _viewAllInvoices();
          break;
        case '6':
          print('Thank you for using the system. Goodbye! 👋');
          return;
        default:
          print('❌ Invalid choice! Please try again.');
      }
    }
  }

  void _displayMenu() {
    print('\n' + '-' * 45);
    print(' MAIN MENU ');
    print('-' * 45);
    print('(1) Add New Product');
    print('(2) View Products');
    print('(3) Create Invoice');
    print('(4) Show Current Invoice Summary');
    print('(5) View All Saved Invoices');
    print('(6) Exit');
    print('-' * 45);
  }

  String _getUserInput(String prompt) {
    stdout.write(prompt);
    return stdin.readLineSync(encoding: utf8)?.trim() ?? '';
  }

  void _addProduct() {
    print('\n➕ Add New Product');

    var name = _getUserInput('Enter product name: ');
    if (name.isEmpty) {
      print('❌ Product name cannot be empty!');
      return;
    }

    var price = double.tryParse(_getUserInput('Enter product price: '));
    if (price == null || price <= 0) {
      print('❌ Invalid price!');
      return;
    }

    var quantity = int.tryParse(_getUserInput('Enter product quantity: '));
    if (quantity == null || quantity <= 0) {
      print('❌ Invalid quantity!');
      return;
    }

    products.add(Product(name, price, quantity));
    print('✅ Product added successfully!');
  }

  void _viewProducts() {
    print('\n📋 Product List');
    if (products.isEmpty) {
      print('No products available.');
      return;
    }

    for (int i = 0; i < products.length; i++) {
      print('${i + 1}. ${products[i]}');
    }
  }

  void _createInvoice() {
    if (products.isEmpty) {
      print('❌ No products available to create an invoice!');
      return;
    }

    print('\n🧾 Create New Invoice');
    currentInvoice = Invoice();

    // Add customer
    var addCustomer = _getUserInput('Add customer data? (y/n): ');
    if (addCustomer.toLowerCase().startsWith('y')) {
      var name = _getUserInput('Enter customer name: ');
      var phone = _getUserInput('Enter customer phone: ');
      if (name.isNotEmpty) {
        currentInvoice!.customer = Customer(name, phone);
        print('✅ Customer data added successfully!');
      }
    }

    // Add products
    _viewProducts();
    while (true) {
      var productChoice = _getUserInput('\nEnter product number to add (0 to finish): ');
      if (productChoice == '0') break;

      var index = int.tryParse(productChoice);
      if (index == null || index < 1 || index > products.length) {
        print('❌ Invalid product number!');
        continue;
      }

      var selectedProduct = products[index - 1];
      var quantityInput = _getUserInput('Enter quantity needed (available: ${selectedProduct.quantity}): ');
      var quantity = int.tryParse(quantityInput);
      if (quantity == null || quantity <= 0 || quantity > selectedProduct.quantity) {
        print('❌ Invalid quantity!');
        continue;
      }

      // Deduct from stock
      selectedProduct.quantity -= quantity;
      var invoiceProduct = Product(selectedProduct.name, selectedProduct.price, quantity);
      currentInvoice!.addProduct(invoiceProduct);
      print('✅ Product added to invoice!');
    }

    // Discount
    var addDiscount = _getUserInput('Add discount? (y/n): ');
    if (addDiscount.toLowerCase().startsWith('y')) {
      var discountInput = _getUserInput('Enter discount percentage (0-100): ');
      var discountValue = double.tryParse(discountInput);
      if (discountValue != null && discountValue > 0 && discountValue <= 100) {
        currentInvoice!.discount = discountValue / 100;
        print('✅ Discount added successfully!');
      } else {
        print('❌ Invalid discount percentage!');
      }
    }

    invoices.add(currentInvoice!);
    print('✅ Invoice created and saved successfully!');
  }

  void _showInvoiceSummary() {
    if (currentInvoice == null || currentInvoice!.products.isEmpty) {
      print('❌ No current invoice or it is empty!');
      return;
    }
    currentInvoice!.displaySummary();
  }

  void _viewAllInvoices() {
    if (invoices.isEmpty) {
      print('\nNo invoices saved yet.');
      return;
    }
    print('\n📜 Saved Invoices (${invoices.length})');
    for (int i = 0; i < invoices.length; i++) {
      print('\nInvoice #${i + 1}');
      invoices[i].displaySummary();
    }
  }
}

// ==============================
//  Main Function
// ==============================

void main() {
  var system = InvoiceManagementSystem();
  system.run();
}
