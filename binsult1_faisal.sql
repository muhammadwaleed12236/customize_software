-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Oct 21, 2026 at 02:01 PM
-- Server version: 8.0.46
-- PHP Version: 8.3.33

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `binsult1_faisal`
--

-- --------------------------------------------------------

--
-- Table structure for table `accounts`
--

CREATE TABLE `accounts` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `head_id` bigint UNSIGNED NOT NULL,
  `account_code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` enum('Debit','Credit') COLLATE utf8mb4_unicode_ci NOT NULL,
  `opening_balance` decimal(15,2) NOT NULL DEFAULT '0.00',
  `opening_date` date DEFAULT NULL,
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `accounts`
--

INSERT INTO `accounts` (`id`, `branch_id`, `head_id`, `account_code`, `title`, `type`, `opening_balance`, `opening_date`, `status`, `created_at`, `updated_at`) VALUES
(1, 4, 1, 'B4-CASH-001', 'cash', 'Debit', 0.00, NULL, 1, '2026-10-14 06:28:08', '2026-10-14 06:28:08');

-- --------------------------------------------------------

--
-- Table structure for table `account_edit_histories`
--

CREATE TABLE `account_edit_histories` (
  `id` bigint UNSIGNED NOT NULL,
  `account_id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `old_opening_balance` decimal(15,2) NOT NULL DEFAULT '0.00',
  `new_opening_balance` decimal(15,2) NOT NULL DEFAULT '0.00',
  `resulting_current_balance` decimal(15,2) NOT NULL DEFAULT '0.00',
  `old_title` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `new_title` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `changes_summary` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `account_heads`
--

CREATE TABLE `account_heads` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `account_heads`
--

INSERT INTO `account_heads` (`id`, `name`, `type`, `status`, `created_at`, `updated_at`) VALUES
(1, 'CASH', NULL, 1, '2026-09-28 07:47:11', '2026-09-28 07:47:11'),
(2, 'BANK', NULL, 1, '2026-09-28 07:47:35', '2026-09-28 07:47:35');

-- --------------------------------------------------------

--
-- Table structure for table `account_ledger_entries`
--

CREATE TABLE `account_ledger_entries` (
  `id` bigint UNSIGNED NOT NULL,
  `account_id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `voucher_type` enum('opening_balance','receipt','payment','expense','manual') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'manual',
  `voucher_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `voucher_id` bigint UNSIGNED DEFAULT NULL,
  `entry_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `transaction_date` date NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `debit` decimal(15,2) NOT NULL DEFAULT '0.00',
  `credit` decimal(15,2) NOT NULL DEFAULT '0.00',
  `running_balance` decimal(15,2) NOT NULL DEFAULT '0.00',
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `branches`
--

CREATE TABLE `branches` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `invoice_counter` int NOT NULL DEFAULT '0',
  `purchase_counter` int NOT NULL DEFAULT '0',
  `po_counter` int NOT NULL DEFAULT '0',
  `booking_counter` int NOT NULL DEFAULT '0',
  `dc_counter` int NOT NULL DEFAULT '0',
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `branches`
--

INSERT INTO `branches` (`id`, `name`, `invoice_counter`, `purchase_counter`, `po_counter`, `booking_counter`, `dc_counter`, `address`, `status`, `number`, `created_at`, `updated_at`) VALUES
(4, 'AL KARAM AUTO', 25, 0, 0, 24, 8, 'BABAR STREET BRANDRETH ROAD LAHORE', 'active', '03254682466', '2026-09-28 07:15:59', '2026-10-21 02:51:21');

-- --------------------------------------------------------

--
-- Table structure for table `branch_accounts`
--

CREATE TABLE `branch_accounts` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `current_balance` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'Positive = Credit (receivable), Negative = Debit (payable)',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `branch_product_codes`
--

CREATE TABLE `branch_product_codes` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `item_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sequence` int NOT NULL DEFAULT '0',
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `branch_transactions`
--

CREATE TABLE `branch_transactions` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL COMMENT 'Branch whose ledger this is',
  `related_branch_id` bigint UNSIGNED DEFAULT NULL COMMENT 'Other branch in transaction',
  `type` enum('debit','credit') COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Debit = payable, Credit = receivable',
  `amount` decimal(12,2) NOT NULL,
  `reference_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'transfer, payment, receipt, voucher',
  `reference_id` bigint UNSIGNED DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `branch_warehouse`
--

CREATE TABLE `branch_warehouse` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `branch_warehouse`
--

INSERT INTO `branch_warehouse` (`id`, `branch_id`, `warehouse_id`, `created_at`, `updated_at`) VALUES
(1, 4, 1, NULL, NULL),
(2, 4, 2, NULL, NULL),
(3, 4, 3, NULL, NULL),
(4, 4, 4, NULL, NULL),
(5, 4, 5, NULL, NULL),
(6, 4, 6, NULL, NULL),
(7, 4, 7, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `brands`
--

CREATE TABLE `brands` (
  `id` bigint UNSIGNED NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `brands`
--

INSERT INTO `brands` (`id`, `name`, `created_at`, `updated_at`) VALUES
(1, 'NTR', '2026-09-28 07:20:23', '2026-09-28 07:20:23'),
(2, 'NTR-D', '2026-09-28 07:20:38', '2026-09-28 07:20:38'),
(3, 'IJ', '2026-09-28 07:20:51', '2026-09-28 07:20:51'),
(4, 'HB', '2026-09-28 07:21:00', '2026-09-28 07:21:00'),
(5, 'CH', '2026-09-28 07:21:08', '2026-09-28 07:21:08'),
(6, 'TCL', '2026-09-28 07:21:17', '2026-09-28 07:21:17'),
(7, 'NPC', '2026-09-28 07:21:27', '2026-09-28 07:21:27'),
(8, 'DELPHI', '2026-09-28 07:21:58', '2026-09-28 07:21:58'),
(9, 'CYPR', '2026-09-28 07:22:19', '2026-09-28 07:22:19'),
(10, 'FYAN', '2026-09-28 07:22:29', '2026-09-28 07:22:29'),
(11, 'JG', '2026-09-28 07:22:58', '2026-09-28 07:22:58'),
(12, 'CG', '2026-09-28 07:23:24', '2026-09-28 07:23:24'),
(13, 'ZH', '2026-09-28 07:23:36', '2026-09-28 07:23:36'),
(14, 'FT', '2026-09-28 07:23:44', '2026-09-28 07:23:44'),
(15, 'LFN', '2026-09-28 07:24:07', '2026-09-28 07:24:07'),
(16, 'SNOW MOUNTAIN', '2026-09-28 07:25:18', '2026-09-28 07:25:18'),
(17, 'RABBIT', '2026-09-28 07:25:31', '2026-09-28 07:25:31'),
(18, 'XT', '2026-09-28 07:25:41', '2026-09-28 07:25:41'),
(19, 'ZYNP', '2026-09-28 07:26:10', '2026-09-28 07:26:10'),
(20, 'YF', '2026-09-28 07:27:25', '2026-09-28 07:27:25'),
(21, 'China', '2026-09-28 08:38:28', '2026-09-28 08:38:28'),
(22, 'Local', '2026-09-28 09:22:27', '2026-09-28 09:22:27'),
(23, 'CKD', '2026-09-30 05:04:16', '2026-09-30 05:04:16'),
(24, 'YM', '2026-10-03 07:15:29', '2026-10-03 07:15:29'),
(25, 'JL', '2026-10-05 08:29:29', '2026-10-05 08:29:29'),
(26, 'JS', '2026-10-05 08:42:40', '2026-10-05 08:42:40'),
(27, 'LONGI', '2026-10-05 09:31:04', '2026-10-05 09:31:04'),
(28, 'CANADIAN', '2026-10-06 03:48:21', '2026-10-06 03:48:21'),
(29, 'OSDA', '2026-10-06 03:48:40', '2026-10-06 03:48:40'),
(30, 'ARM', '2026-10-06 03:48:57', '2026-10-06 03:48:57'),
(31, 'JINKO', '2026-10-06 03:49:20', '2026-10-06 03:49:20'),
(32, 'XC', '2026-10-07 08:10:14', '2026-10-07 08:10:14'),
(33, 'YTR', '2026-10-07 08:41:31', '2026-10-07 08:41:31'),
(34, 'JSD', '2026-10-08 08:51:15', '2026-10-08 08:51:15'),
(35, 'YD', '2026-10-12 07:31:44', '2026-10-12 07:31:44'),
(36, 'PY', '2026-10-12 08:36:45', '2026-10-12 08:36:45');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `name`, `created_at`, `updated_at`) VALUES
(1, 'PETER PARTS', '2026-09-28 07:18:40', '2026-09-28 07:18:40'),
(2, 'SOLAR PANEL', '2026-10-05 09:30:23', '2026-10-05 09:30:23'),
(3, 'GENERATOR PARTS', '2026-10-13 08:18:20', '2026-10-13 08:18:20');

-- --------------------------------------------------------

--
-- Table structure for table `chart_of_accounts`
--

CREATE TABLE `chart_of_accounts` (
  `id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `complaints`
--

CREATE TABLE `complaints` (
  `id` bigint UNSIGNED NOT NULL,
  `complaint_no` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `scenario_type` enum('walk_in','remote','home_service') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'walk_in',
  `customer_id` bigint UNSIGNED DEFAULT NULL,
  `customer_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customer_mobile` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customer_address` text COLLATE utf8mb4_unicode_ci,
  `product_id` bigint UNSIGNED DEFAULT NULL,
  `product_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `product_serial` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `product_model` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_product_part` tinyint(1) NOT NULL DEFAULT '0',
  `product_part_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issue_description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `complaint_date` date NOT NULL,
  `photo_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('pending','in_progress','resolved','closed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `resolution_type` enum('exchanged','repaired','refunded','pending_stock','none') COLLATE utf8mb4_unicode_ci DEFAULT 'none',
  `resolution_notes` text COLLATE utf8mb4_unicode_ci,
  `repair_price` decimal(15,2) DEFAULT '0.00',
  `resolved_date` date DEFAULT NULL,
  `resolved_by` bigint UNSIGNED DEFAULT NULL,
  `barcode_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `complaint_home_services`
--

CREATE TABLE `complaint_home_services` (
  `id` bigint UNSIGNED NOT NULL,
  `complaint_id` bigint UNSIGNED NOT NULL,
  `technician_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `visit_date` date NOT NULL,
  `visit_time` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `visiting_charges` decimal(10,2) NOT NULL DEFAULT '0.00',
  `charges_paid` tinyint(1) NOT NULL DEFAULT '0',
  `visit_notes` text COLLATE utf8mb4_unicode_ci,
  `visit_status` enum('scheduled','visited','resolved','follow_up') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'scheduled',
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `complaint_replacements`
--

CREATE TABLE `complaint_replacements` (
  `id` bigint UNSIGNED NOT NULL,
  `complaint_id` bigint UNSIGNED NOT NULL,
  `replacement_slip_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `claim_status` enum('pending','claimed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'claimed',
  `claimed_at` timestamp NULL DEFAULT NULL,
  `claimed_by` bigint UNSIGNED DEFAULT NULL,
  `issued_product_id` bigint UNSIGNED DEFAULT NULL,
  `quantity` decimal(12,3) NOT NULL DEFAULT '1.000',
  `is_issued_part` tinyint(1) NOT NULL DEFAULT '0',
  `issued_part_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `source_location_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `source_warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `collect_damaged` tinyint(1) NOT NULL DEFAULT '0',
  `collected_damaged_product_id` bigint UNSIGNED DEFAULT NULL,
  `damaged_qty` decimal(12,3) NOT NULL DEFAULT '0.000',
  `is_collected_part` tinyint(1) NOT NULL DEFAULT '0',
  `collected_part_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `damaged_status` enum('retained_at_shop','transferred_to_warehouse','none') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'none',
  `transferred_warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `complaint_status_logs`
--

CREATE TABLE `complaint_status_logs` (
  `id` bigint UNSIGNED NOT NULL,
  `complaint_id` bigint UNSIGNED NOT NULL,
  `old_status` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `new_status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `changed_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `customers`
--

CREATE TABLE `customers` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `customer_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `customer_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customer_name_ur` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cnic` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `filer_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `zone` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_person` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mobile` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_person_2` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mobile_2` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_address_2` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customer_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `opening_balance` decimal(15,2) NOT NULL,
  `credit_limit` decimal(15,2) DEFAULT NULL,
  `no_credit_limit` tinyint(1) NOT NULL DEFAULT '0',
  `address` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `status` enum('active','inactive') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `customers`
--

INSERT INTO `customers` (`id`, `branch_id`, `customer_id`, `customer_name`, `customer_name_ur`, `cnic`, `filer_type`, `zone`, `contact_person`, `mobile`, `email_address`, `contact_person_2`, `mobile_2`, `email_address_2`, `customer_type`, `opening_balance`, `credit_limit`, `no_credit_limit`, `address`, `created_at`, `updated_at`, `status`) VALUES
(1, 4, 'CUST-04-0001', '786 AUTO DASKA', '786 آٹو  ڈ سکہ', NULL, 'filer', NULL, NULL, '03006427751', NULL, NULL, NULL, NULL, 'credit', 267392.00, NULL, 1, 'DASKA', '2026-09-28 07:56:11', '2026-10-14 03:39:06', 'active'),
(2, 4, 'CUST-04-0002', 'M YOUSAF MULTAN', 'ایم یوسف  ملتان', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 2353679.00, 3000000.00, 0, 'MULTAN', '2026-09-28 07:59:34', '2026-09-28 08:10:33', 'active'),
(3, 4, 'CUST-04-0003', 'AL SHAFI MULTAN', 'الشفیع مشینری ملتان', NULL, 'filer', NULL, NULL, '03006358335', NULL, NULL, NULL, NULL, 'credit', 5948775.00, 10000000.00, 0, 'MULTAN', '2026-09-28 08:03:11', '2026-09-29 02:40:00', 'active'),
(4, 4, 'CUST-04-0004', 'IDEAL AUTO SUKHAR', 'ائیڈیل آٹو  سکھر', NULL, 'filer', NULL, NULL, '03003104020', NULL, NULL, NULL, NULL, 'credit', 4537550.00, 7500000.00, 0, 'SUKHAR', '2026-09-28 08:46:21', '2026-09-29 02:40:56', 'active'),
(5, 4, 'CUST-04-0005', 'ITFAQ AUTO D G KHAN', 'اتفاق آٹو  ڈیرہ غازی خان', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 586595.00, 1000000.00, 0, 'D G KHAN', '2026-09-28 08:47:48', '2026-09-29 02:42:17', 'active'),
(6, 4, 'CUST-04-0006', 'ISLAM MILL STORE CHISTIAN', 'اسلام مل سٹور چشتیاں', NULL, 'filer', NULL, NULL, '03451361224', NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'CHISTIAN', '2026-09-28 08:49:49', '2026-09-29 02:46:07', 'active'),
(7, 4, 'CUST-04-0007', 'M ARSHAD KHANEWAL', 'ایم ارشاد  خانیوال', NULL, 'filer', NULL, NULL, '03006887906', NULL, NULL, NULL, NULL, 'credit', 258739.00, 1000000.00, 0, 'KHANEWAL', '2026-09-28 08:51:36', '2026-09-29 02:48:10', 'active'),
(8, 4, 'CUST-04-0008', 'S M AUTO ARIFWALA', 'S.M آٹو  عارف والا', NULL, 'filer', NULL, NULL, '03008752738', NULL, NULL, NULL, NULL, 'credit', 267190.00, 500000.00, 0, 'ARIFWALA', '2026-09-28 08:53:01', '2026-09-29 02:50:06', 'active'),
(9, 4, 'CUST-04-0009', 'M ISMAIL AUTO RAJANPUR', 'ایم اسماعیل آٹو راجن پور', NULL, 'filer', NULL, NULL, '03343096372', NULL, NULL, NULL, NULL, 'credit', 3245565.00, 4000000.00, 0, 'RAJANPUR', '2026-09-28 08:55:42', '2026-09-29 02:51:37', 'active'),
(10, 4, 'CUST-04-0010', 'AKBAR PIPE STORE LAYYA', 'اکبر پائپ سٹور  لیہ', NULL, 'filer', NULL, NULL, '362587', NULL, NULL, NULL, NULL, 'credit', 362587.00, 750000.00, 0, 'LAYYA', '2026-09-28 08:57:04', '2026-09-29 02:52:57', 'active'),
(11, 4, 'CUST-04-0011', 'AFZAL AUTO PIPLAN', 'افضل آٹو   پپلاں', NULL, 'filer', NULL, NULL, '03007789820', NULL, NULL, NULL, NULL, 'credit', 825705.00, 2000000.00, 0, 'PIPLAN', '2026-09-28 09:01:37', '2026-09-29 02:54:18', 'active'),
(12, 4, 'CUST-04-0012', '786 AUTO PARIYANWALI', '786 آٹو  پاریاں والی', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 98800.00, 50000000.00, 0, 'PARIYAWALI', '2026-09-28 09:02:28', '2026-10-06 08:55:28', 'active'),
(13, 4, 'CUST-04-0013', 'S S D MIRPUR MATHELO', 'S S D مشینری میرپور متھیلو', NULL, 'filer', NULL, NULL, '03342549464', NULL, NULL, NULL, NULL, 'credit', 0.00, 1000000.00, 0, 'MIRPUR MATHELO', '2026-09-28 09:04:22', '2026-09-29 02:57:52', 'active'),
(14, 4, 'CUST-04-0014', 'TAWAKAL MACHINREY SARGODA', 'توکل مشینری  سرگودھا', NULL, 'filer', NULL, NULL, '03107509966', NULL, NULL, NULL, NULL, 'credit', 1753510.00, 2500000.00, 0, 'SARGODA', '2026-09-28 09:05:25', '2026-09-29 06:44:59', 'active'),
(15, 4, 'CUST-04-0015', 'ARSHAD SAB KOT LAKHPAT', 'ارشد صاحب کوٹ لکھپت', NULL, 'filer', NULL, NULL, '03218892045', NULL, NULL, NULL, NULL, 'credit', 1.00, NULL, 1, 'LAKHPAT', '2026-09-29 06:11:04', '2026-09-29 07:16:47', 'active'),
(16, 4, 'CUST-04-0016', 'AMJAD SAB SHARQPUR', 'امجد صاحب شرقپور شریف', NULL, 'filer', NULL, NULL, '03000137426', NULL, NULL, NULL, NULL, 'credit', 2.00, NULL, 1, 'SHARQPUR', '2026-09-29 06:12:26', '2026-09-29 07:17:20', 'active'),
(17, 4, 'CUST-04-0017', 'ZAMENDHAR AUTO MANDIKY GORAYA', 'زمیندارہ آٹوز منڈیکےگورائیہ', NULL, 'filer', NULL, NULL, '03404287400', NULL, NULL, NULL, NULL, 'credit', 3.00, NULL, 1, 'MANDIKY GORAYA', '2026-09-29 06:13:39', '2026-09-29 07:17:35', 'active'),
(18, 4, 'CUST-04-0018', 'M RAMZAN KHARADIA SHARQPUR', 'ایم رمضان خرادیہ شرقپورشریف', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 4.00, NULL, 1, 'SHARQPUR', '2026-09-29 06:14:33', '2026-09-29 07:17:54', 'active'),
(19, 4, 'CUST-04-0019', 'BABAR MILL STORE  LODHRAN', 'بابر مل سٹور لودھرں', NULL, 'filer', NULL, NULL, '03010005544', NULL, NULL, NULL, NULL, 'credit', 5.00, NULL, 1, 'LODHRAN', '2026-09-29 06:15:41', '2026-09-29 07:19:13', 'active'),
(20, 4, 'CUST-04-0020', 'CHUGHTAI HARDWARE SHARAQPUR', 'چغتائی الیکٹرک شرقپورشریف', NULL, 'filer', NULL, NULL, '03096144442', NULL, NULL, NULL, NULL, 'credit', 6.00, NULL, 1, 'SHARQPUR', '2026-09-29 06:16:51', '2026-09-29 07:23:53', 'active'),
(21, 4, 'CUST-04-0021', 'CHINA TUEWELL D G KHAN', 'چائینہ ٹیوب ویل ڈیرہ غازی خان', NULL, 'filer', NULL, NULL, '03216788682', NULL, NULL, NULL, NULL, 'credit', 7.00, NULL, 1, 'DG KHAN', '2026-09-29 06:23:14', '2026-09-29 07:27:24', 'active'),
(22, 4, 'CUST-04-0022', 'PAK CHINA  JARAWALA', 'پاک چائینہ جڑانوالہ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 8.00, NULL, 1, 'JARAWALA', '2026-09-29 06:24:27', '2026-09-29 07:29:16', 'active'),
(23, 4, 'CUST-04-0023', '786 AUTO AROTI', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'AROTI', '2026-09-29 06:25:20', '2026-09-29 06:25:20', 'active'),
(24, 4, 'CUST-04-0024', 'EHSAN TRADER BHAKKAR', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'BHAKKAR', '2026-09-29 06:26:30', '2026-09-29 06:30:01', 'active'),
(25, 4, 'CUST-04-0025', 'ABABEEL AUTO PANO AQIL', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'PANO AQIL', '2026-09-29 06:30:53', '2026-09-29 06:30:53', 'active'),
(26, 4, 'CUST-04-0026', 'AKBAR HARDWARE NAWABSHAH', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'NAWABSHAH', '2026-09-29 06:31:25', '2026-09-29 06:31:25', 'active'),
(27, 4, 'CUST-04-0027', 'ALKARAM AUTO MULTAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 06:32:12', '2026-09-29 06:32:12', 'active'),
(28, 4, 'CUST-04-0028', 'AMJAD MACHINERY MULTAN', 'امجد مشینری ملتان', NULL, 'filer', NULL, NULL, '03006888899', NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 06:33:22', '2026-09-29 07:31:01', 'active'),
(29, 4, 'CUST-04-0029', 'AKHTAR MACHINERY STORE MULTAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 06:33:55', '2026-09-29 06:33:55', 'active'),
(30, 4, 'CUST-04-0030', 'BILAL AUTO FAISALABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'FAISALABAD', '2026-09-29 06:34:28', '2026-09-29 06:34:28', 'active'),
(31, 4, 'CUST-04-0031', 'BHATAI MACHINREY GHOTKI', 'بھٹائی مشینری گھوٹکی', NULL, 'filer', NULL, NULL, '03023483551', NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'GHOTKI', '2026-09-29 06:38:38', '2026-09-30 06:51:45', 'active'),
(32, 4, 'CUST-04-0032', 'BHATTI AUTO PULBARIKA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'PULBARIKA', '2026-09-29 06:39:21', '2026-09-29 06:39:21', 'active'),
(33, 4, 'CUST-04-0033', 'B.G.T MILL STORE USTA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'USTA', '2026-09-29 06:40:10', '2026-09-29 06:40:10', 'active'),
(34, 4, 'CUST-04-0034', '786 AUTO KARACHI', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KARACHI', '2026-09-29 06:41:50', '2026-09-29 06:41:50', 'active'),
(35, 4, 'CUST-04-0035', 'PAK CHINA KARACHI', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KARACHI', '2026-09-29 06:42:27', '2026-09-29 06:42:27', 'active'),
(36, 4, 'CUST-04-0036', 'JANAN AUTO TARANDA M. PANAH', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'TARANDA M. PANAH', '2026-09-29 06:43:17', '2026-09-29 06:43:17', 'active'),
(37, 4, 'CUST-04-0037', 'JAMALY TRACTOR DADU', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DADU', '2026-09-29 06:45:10', '2026-09-29 06:45:10', 'active'),
(38, 4, 'CUST-04-0038', 'CH SHAFIQUE AUTO CHOPAR HATTA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'CHOPAR HATTA', '2026-09-29 06:46:27', '2026-09-29 06:46:27', 'active'),
(39, 4, 'CUST-04-0039', 'CH IRFAN HYDERABAD THAL', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD THAL', '2026-09-29 06:47:02', '2026-09-29 06:47:02', 'active'),
(40, 4, 'CUST-04-0040', 'JAMSHED SATAR AUTO SHEHIRSULTAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SHEHIRSULTAN', '2026-09-29 06:47:42', '2026-09-29 06:47:42', 'active'),
(41, 4, 'CUST-04-0041', 'CHINA MACHINREY STORE SAFDERABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SAFDERABAD', '2026-09-29 06:48:14', '2026-09-29 06:48:14', 'active'),
(42, 4, 'CUST-04-0042', 'HAFIZ AUTO ABDULHAKIM', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'ABDULHAKIM', '2026-09-29 06:48:49', '2026-09-29 06:48:49', 'active'),
(43, 4, 'CUST-04-0043', 'HAFIZ AUTO MORIMENABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MORIMENABAD', '2026-09-29 06:49:22', '2026-09-29 06:49:22', 'active'),
(44, 4, 'CUST-04-0044', 'KHALID AUTO SHEIKHUPURA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SHEIKHUPURA', '2026-09-29 06:49:57', '2026-09-29 06:49:57', 'active'),
(45, 4, 'CUST-04-0045', 'KHALID HARDWARE  DASKA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DASKA', '2026-09-29 06:50:58', '2026-09-29 06:50:58', 'active'),
(46, 4, 'CUST-04-0046', 'HAFIZ HARDWARE STORE NAROWAL', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'NAROWAL', '2026-09-29 06:51:31', '2026-09-29 06:51:31', 'active'),
(47, 4, 'CUST-04-0047', 'HAMZA MACHINERY NAROWAL', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'NAROWAL', '2026-09-29 06:52:19', '2026-09-29 06:52:19', 'active'),
(48, 4, 'CUST-04-0048', 'HAJI SARWAR MANDI FAIZABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MANDI FAIZABAD', '2026-09-29 06:53:00', '2026-09-29 06:53:00', 'active'),
(49, 4, 'CUST-04-0049', 'DASTGIR AUTO SHEIKHUPURA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SHEIKHUPURA', '2026-09-29 06:53:35', '2026-09-29 06:53:35', 'active'),
(50, 4, 'CUST-04-0050', 'HAFIZ MACHINREY MULTAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 06:54:09', '2026-09-29 06:54:09', 'active'),
(51, 4, 'CUST-04-0051', 'DATA MACHINERY MULTAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 06:54:38', '2026-09-29 06:54:38', 'active'),
(52, 4, 'CUST-04-0052', 'DEEN MUHAMMAD DOKI', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DOKI', '2026-09-29 06:55:18', '2026-09-29 06:55:18', 'active'),
(53, 4, 'CUST-04-0053', 'DAWARQA DASS MACHINREY STORE GHOTKI', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'GHOTKI', '2026-09-29 06:57:55', '2026-09-29 06:57:55', 'active'),
(54, 4, 'CUST-04-0054', 'DELUXE AUTO  ROHRI', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'ROHRI', '2026-09-29 06:58:58', '2026-09-29 06:58:58', 'active'),
(55, 4, 'CUST-04-0055', 'DASKA PETER HOUSE', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DASKA', '2026-09-29 06:59:36', '2026-09-29 06:59:36', 'active'),
(56, 4, 'CUST-04-0056', 'ZULFAQAT ALI   MUPALKY', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MUPALKY', '2026-09-29 07:00:28', '2026-09-29 07:00:28', 'active'),
(57, 4, 'CUST-04-0057', 'RIZWAN MACHINERY MULTAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 07:01:05', '2026-09-29 07:01:05', 'active'),
(58, 4, 'CUST-04-0058', 'REHAN YAQOOB JHELUM', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'JHELUM', '2026-09-29 07:01:35', '2026-09-29 07:01:35', 'active'),
(59, 4, 'CUST-04-0059', 'RAJA MILL STORE USTA.M', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'USTA.M', '2026-09-29 07:02:06', '2026-09-29 07:02:06', 'active'),
(60, 4, 'CUST-04-0060', 'RAMESH AUTORAMESH AUTO MEHR', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MEHR', '2026-09-29 07:02:42', '2026-09-29 07:02:42', 'active'),
(61, 4, 'CUST-04-0061', 'KHAN MACHINTEY QUETTA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'QUETTA', '2026-09-29 07:03:12', '2026-09-29 07:03:12', 'active'),
(62, 4, 'CUST-04-0062', 'RAHMAN AUTO HAWALI LAKHA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HAWALI LAKHA', '2026-09-29 07:04:58', '2026-09-29 07:04:58', 'active'),
(63, 4, 'CUST-04-0063', 'SINDH HARDWARE HYDERABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD', '2026-09-29 07:05:28', '2026-09-29 07:05:28', 'active'),
(64, 4, 'CUST-04-0064', 'SAEED AUTO HYDERABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD', '2026-09-29 07:06:13', '2026-09-29 07:06:13', 'active'),
(65, 4, 'CUST-04-0065', 'SALMAN HARDWARE SHARAQ PUR', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SHARAQPUR', '2026-09-29 07:07:04', '2026-09-29 07:07:04', 'active'),
(66, 4, 'CUST-04-0066', 'SADAR MACHINERY STORE BHAN SAEEDABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SAEEDABAD', '2026-09-29 07:08:44', '2026-09-29 07:08:44', 'active'),
(67, 4, 'CUST-04-0067', 'ZIA AUTO KOTLA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KOTLA', '2026-09-29 07:09:16', '2026-09-29 07:09:16', 'active'),
(68, 4, 'CUST-04-0068', 'SABIR CHINA PARTS ZAHIR PIR', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'ZAHIRPIR', '2026-09-29 07:09:55', '2026-09-29 07:09:55', 'active'),
(69, 4, 'CUST-04-0069', 'SHARAFAT AUTO PINDI PATIYA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'PINDI PATIYA', '2026-09-29 07:10:24', '2026-09-29 07:10:24', 'active'),
(70, 4, 'CUST-04-0070', 'AMIR TRADER MULTAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 07:11:01', '2026-09-29 07:11:01', 'active'),
(71, 4, 'CUST-04-0071', 'IRFAN TRADER LAYYA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'LAYYA', '2026-09-29 07:11:50', '2026-09-29 07:11:50', 'active'),
(72, 4, 'CUST-04-0072', 'SHAFI MUGHAL SUKKUR', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SUKKUR', '2026-09-29 07:12:48', '2026-09-29 07:12:48', 'active'),
(73, 4, 'CUST-04-0073', 'UMER AUTO FAZAL PUR', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'FAZAL PUR', '2026-09-29 07:13:58', '2026-09-29 07:13:58', 'active'),
(74, 4, 'CUST-04-0074', 'ABDUL BARI DOKI', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DOKI', '2026-09-29 07:14:26', '2026-09-29 07:14:26', 'active'),
(75, 4, 'CUST-04-0075', 'UMAR GENRATOR MARDAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MARDAN', '2026-09-29 07:15:08', '2026-09-29 07:15:33', 'active'),
(76, 4, 'CUST-04-0076', 'ABDUL SATTAR AUTO SHEHIR SULTAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SHEHIR SULTAN', '2026-09-29 07:16:17', '2026-09-29 07:16:17', 'active'),
(77, 4, 'CUST-04-0077', 'IMRAN AUTOS HYDERABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD', '2026-09-29 07:17:05', '2026-09-29 07:17:05', 'active'),
(78, 4, 'CUST-04-0078', 'TAYYABA MILL STORE JHANG', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'JHANG', '2026-09-29 07:18:36', '2026-09-29 07:18:36', 'active'),
(79, 4, 'CUST-04-0079', 'TAYYAB T/S M PURE DEWAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DEWAN', '2026-09-29 07:19:16', '2026-09-29 07:19:16', 'active'),
(80, 4, 'CUST-04-0080', 'FAIZAN HAIDER FAROOQ ABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'FAROOQ ABAD', '2026-09-29 07:19:52', '2026-09-29 07:19:52', 'active'),
(81, 4, 'CUST-04-0081', 'KISAN AUTO JALALPUR JATTA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'JALALPUR JATTA', '2026-09-29 07:20:42', '2026-09-29 07:20:42', 'active'),
(82, 4, 'CUST-04-0082', 'KISAN TRACTOR PINDI PATIYA', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'PINDI PATIYA', '2026-09-29 07:21:21', '2026-09-29 07:21:21', 'active'),
(83, 4, 'CUST-04-0083', 'SHAFI AUTO RAHIM YAR KHAN', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'RAHIM YAR KHAN', '2026-09-29 07:24:36', '2026-09-29 07:24:36', 'active'),
(84, 4, 'CUST-04-0084', 'FAQIR MACHINERY HYDERABAD', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD', '2026-09-29 07:31:15', '2026-09-29 07:31:15', 'active'),
(85, 4, 'CUST-04-0085', 'FIAZ AUTO D.G.KHAN', 'فیاض آٹو ڈیرہ غاذی خاں', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'D.G.KHAN', '2026-09-29 07:35:21', '2026-10-01 07:49:37', 'active'),
(86, 4, 'CUST-04-0086', 'GULISTAN AUTO CENTAR MULTAN', 'گلستان آٹو ملتان', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 07:36:09', '2026-10-01 07:47:50', 'active'),
(87, 4, 'CUST-04-0087', 'ABDUL RAHMAN MACHIANRY KARACHI', 'عبدالرحمن مشینری سٹور کراچی', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KARACHI', '2026-09-29 07:41:46', '2026-09-30 09:45:02', 'active'),
(88, 4, 'CUST-04-0088', 'MIAN AUTO SUPPLY', NULL, NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, NULL, '2026-09-29 07:45:43', '2026-09-29 07:45:43', 'active'),
(89, 4, 'CUST-04-0089', 'LUCKY MACHIANRY STOR KARACHI', 'لکی مشینری سٹور کراچی', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KARACHI', '2026-09-29 07:46:27', '2026-09-30 09:44:05', 'active'),
(90, 4, 'CUST-04-0090', 'LABAIK TRADER MORO', 'لبیک ٹریڈر مرو', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MORO', '2026-09-29 07:46:57', '2026-09-30 09:43:39', 'active'),
(91, 4, 'CUST-04-0091', 'MADINA MACHINERY DASKA', 'مدینہ مشینری سٹور ڈسکہ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DASKA', '2026-09-29 07:47:31', '2026-09-30 09:43:03', 'active'),
(92, 4, 'CUST-04-0092', 'MOIN MUAAZ MULTAN', 'معین معاذ ملتان', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 07:48:11', '2026-09-30 09:42:33', 'active'),
(93, 4, 'CUST-04-0093', 'ADIL AUTO ENGINEERING', 'عادل آٹو انجینئرنگ گوجرہ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'GOJRA', '2026-09-29 07:49:22', '2026-09-30 09:41:40', 'active'),
(94, 4, 'CUST-04-0094', 'M ALI MORO', 'ایم علی مورو', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MORO', '2026-09-29 07:49:56', '2026-09-30 09:40:45', 'active'),
(95, 4, 'CUST-04-0095', 'MUNIR AUTO HYDERABAD', 'منیر آٹو حیدرآباد', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD', '2026-09-29 07:50:24', '2026-09-30 06:56:26', 'active'),
(96, 4, 'CUST-04-0096', 'QALANDARY HYDERABAD', 'قلندری مشینری حیدر آباد', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD', '2026-09-29 07:51:25', '2026-09-30 06:55:49', 'active'),
(97, 4, 'CUST-04-0097', 'MIRZA BASHIR NAROWAL', 'مرزا بشیر نارووال', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'NAROWAL', '2026-09-29 07:51:57', '2026-09-30 06:55:12', 'active'),
(98, 4, 'CUST-04-0098', 'MEMON AUTO HALA', 'میمن آٹو ھالہ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HALA', '2026-09-29 07:52:25', '2026-09-30 06:50:35', 'active'),
(99, 4, 'CUST-04-0099', 'MUSHTAAQ MOTER JEHLAM', 'مشتاق موٹر جہلم', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'JEHLUM', '2026-09-29 07:53:00', '2026-09-30 06:49:06', 'active'),
(100, 4, 'CUST-04-0100', 'MUMTAZ MACHINREY RAWALPINDI', 'ممتاز مشینری راولپنڈی', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'RAWALPINDI', '2026-09-29 07:53:59', '2026-09-30 06:48:28', 'active'),
(101, 4, 'CUST-04-0101', 'MADNI MACHINREY HYDERABAD', 'مدنی مشینری حیدرآباد', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD', '2026-09-29 07:54:54', '2026-09-30 06:47:55', 'active'),
(102, 4, 'CUST-04-0102', 'GOLDEN HARDWARE MIRPUR KHAS', 'گولڈن ہارڈ ویئر میرپور خاص', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MIRPUR KHAS', '2026-09-29 07:55:19', '2026-09-30 06:47:09', 'active'),
(103, 4, 'CUST-04-0103', 'MUHAMMADI TRADER HYDERABAD', 'محمدی ٹریڈر حیدرآباد', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD', '2026-09-29 07:57:29', '2026-09-30 06:46:30', 'active'),
(104, 4, 'CUST-04-0104', 'WATAN MACHINREY QUETTA', 'وطن مشینری سورج گنج بازار کوئٹہ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'QUETTA', '2026-09-29 07:58:05', '2026-09-30 06:45:07', 'active'),
(105, 4, 'CUST-04-0105', 'LUCKY MACHINREY SARGHODA', 'لکی مشینری سرگودھا', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SARGHODA', '2026-09-29 07:58:36', '2026-09-30 06:44:12', 'active'),
(106, 4, 'CUST-04-0106', 'MANZOOR MACHINERY DASKA', 'منظور مشینری ڈسکہ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DASKA', '2026-09-29 07:59:03', '2026-09-30 06:43:47', 'active'),
(107, 4, 'CUST-04-0107', 'MANZOOR MACHINERY MCLEOD GANJ', 'منظور مشینری میکلوڈ گنج', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MCLEOD GANJ', '2026-09-29 07:59:35', '2026-09-30 06:43:19', 'active'),
(108, 4, 'CUST-04-0108', 'NEW MAKKAH AUTO DERA GHAZI KHAN', 'نیو مکہ آٹو ڈیرہ غازی  خاں', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DERA GHAZI KHAN', '2026-09-29 08:00:13', '2026-09-30 06:42:07', 'active'),
(109, 4, 'CUST-04-0109', 'NEW LUCKY MACHINERY SARGODHA', 'نیو لکی مشینری سرگودھا', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SARGODHA', '2026-09-29 08:00:55', '2026-09-30 06:40:20', 'active'),
(110, 4, 'CUST-04-0110', 'NADEEM HUSSAIN MULTAN', 'ندیم حسین ملتان', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MULTAN', '2026-09-29 08:01:41', '2026-09-30 06:39:27', 'active'),
(111, 4, 'CUST-04-0111', 'NATIONAL MACHINREY KHANBELA', 'نیشنل مشینری خان  بیلہ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KHANBELA', '2026-09-29 08:02:29', '2026-09-30 06:38:10', 'active'),
(112, 4, 'CUST-04-0112', 'NIAZ IRON OBARO SIND', 'نیاز ائرن اوباڑو سندھ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'OBARO SIND', '2026-09-29 08:04:02', '2026-09-30 06:37:29', 'active'),
(113, 4, 'CUST-04-0113', 'NOUMAN MACHINREY D I KHAN', 'نعمان مشینری ڈیرہ اسماعیل خان', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'DERA ISMAIL KHAN', '2026-09-29 08:04:38', '2026-09-30 06:44:43', 'active'),
(114, 4, 'CUST-04-0114', 'NATIONAL MACHINERY STORE RADHAN', 'نیشنل مشینری سٹور رادھن', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'RADHAN', '2026-09-29 08:05:19', '2026-09-30 06:35:48', 'active'),
(115, 4, 'CUST-04-0115', 'LAHORE MACHINERY MANDI BAHAUDDIN', 'لاہور مشینری منڈی بہاولدین', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'MANDI BAHAUDDIN', '2026-09-29 08:05:50', '2026-09-30 06:34:15', 'active'),
(116, 4, 'CUST-04-0116', 'MEHRAN AUTO HYDERABAD', 'مہران اٹو حیدراباد', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'HYDERABAD', '2026-09-29 08:06:33', '2026-09-30 06:33:49', 'active'),
(117, 4, 'CUST-04-0117', 'UNITED TRACTOR SIALKOT', 'یونائیڈ ٹریکٹر سیالکوٹ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SIALKOT', '2026-09-29 08:07:55', '2026-09-30 06:40:28', 'active'),
(118, 4, 'CUST-04-0118', 'M SALEEM RAJANPUR', 'ایم سلیم راجن پور', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'RAJANPUR', '2026-09-29 08:09:16', '2026-09-30 06:31:20', 'active'),
(119, 4, 'CUST-04-0119', 'PAK CHINA BHAWALPUR', 'پاک چائنہ بہاولپور', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'BHAWALPUR', '2026-09-29 08:09:40', '2026-09-30 06:30:56', 'active'),
(120, 4, 'CUST-04-0120', 'HN TRADERS KARACHI', 'HN ٹریڈر کراچی', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KARACHI', '2026-09-29 08:10:16', '2026-09-30 06:30:28', 'active'),
(121, 4, 'CUST-04-0121', 'PAKISTAN MACHINERY JHANG', 'پاکستان مشینری سٹور جنگ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'JHANG', '2026-09-29 08:10:37', '2026-09-30 06:29:34', 'active'),
(122, 4, 'CUST-04-0122', 'M SALEEM KOT MATHAN', 'ایم سلیم کوٹ مٹھن', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KOT MATHAN', '2026-09-29 08:11:03', '2026-09-30 06:29:12', 'active'),
(123, 4, 'CUST-04-0123', 'SAEED PETER KAMOKI', 'سعید پیٹر کاموکی', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KAMOKI', '2026-09-29 08:11:30', '2026-09-30 06:28:46', 'active'),
(124, 4, 'CUST-04-0124', 'HAFIZ PETER GUJRANWALA', 'حافظ پیٹر گجرانوالہ', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'GUJRANWALA', '2026-09-29 08:11:56', '2026-09-30 06:28:13', 'active'),
(125, 4, 'CUST-04-0125', 'RIZWAN MACHINERY SHUJABAD', 'رضوان مشینری شجاع آباد', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'SHUJABAD', '2026-09-29 08:12:18', '2026-09-30 06:41:41', 'active'),
(126, 4, 'CUST-04-0126', 'ABDULALLAH KABAL', 'عبداللہ کابل', NULL, 'filer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'credit', 0.00, NULL, 1, 'KABAL', '2026-09-29 08:12:40', '2026-09-30 06:25:25', 'active'),
(127, 4, 'CUST-04-0127', 'AMIR MACHINERY SARGODHA', 'عامر مشینری سرگودها', '4410334567890', 'filer', NULL, NULL, '03123176116', NULL, NULL, NULL, NULL, 'credit', 20000.00, NULL, 1, 'SARGODHA', '2026-09-29 08:13:02', '2026-10-14 03:36:10', 'active');

-- --------------------------------------------------------

--
-- Table structure for table `customer_ledgers`
--

CREATE TABLE `customer_ledgers` (
  `id` bigint UNSIGNED NOT NULL,
  `customer_id` bigint UNSIGNED NOT NULL,
  `transaction_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `reference_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `admin_or_user_id` bigint UNSIGNED NOT NULL,
  `previous_balance` decimal(12,2) NOT NULL,
  `closing_balance` decimal(12,2) NOT NULL,
  `opening_balance` decimal(15,2) NOT NULL DEFAULT '0.00',
  `total_debit` decimal(15,2) NOT NULL DEFAULT '0.00',
  `total_credit` decimal(15,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `customer_ledgers`
--

INSERT INTO `customer_ledgers` (`id`, `customer_id`, `transaction_type`, `reference_id`, `description`, `admin_or_user_id`, `previous_balance`, `closing_balance`, `opening_balance`, `total_debit`, `total_credit`, `created_at`, `updated_at`) VALUES
(1, 1, NULL, NULL, NULL, 7, 0.00, 267392.00, 267392.00, 0.00, 0.00, '2026-09-28 07:56:11', '2026-09-28 07:56:11'),
(2, 2, NULL, NULL, NULL, 7, 0.00, 2353679.00, 2353679.00, 0.00, 0.00, '2026-09-28 07:59:35', '2026-09-28 07:59:35'),
(3, 3, NULL, NULL, NULL, 7, 0.00, 5948775.00, 5948775.00, 0.00, 0.00, '2026-09-28 08:03:11', '2026-09-28 08:03:11'),
(4, 4, NULL, NULL, NULL, 7, 0.00, 4537550.00, 4537550.00, 0.00, 0.00, '2026-09-28 08:46:21', '2026-09-28 08:46:21'),
(5, 5, NULL, NULL, NULL, 7, 0.00, 586595.00, 586595.00, 0.00, 0.00, '2026-09-28 08:47:48', '2026-09-28 08:47:48'),
(6, 7, NULL, NULL, NULL, 7, 0.00, 258739.00, 258739.00, 0.00, 0.00, '2026-09-28 08:51:36', '2026-09-28 08:51:36'),
(7, 8, NULL, NULL, NULL, 7, 0.00, 267190.00, 267190.00, 0.00, 0.00, '2026-09-28 08:53:01', '2026-09-28 08:53:01'),
(8, 9, NULL, NULL, NULL, 7, 0.00, 3245565.00, 3245565.00, 0.00, 0.00, '2026-09-28 08:55:42', '2026-09-28 08:55:42'),
(9, 10, NULL, NULL, NULL, 7, 0.00, 362587.00, 362587.00, 0.00, 0.00, '2026-09-28 08:57:04', '2026-09-28 08:57:04'),
(10, 11, NULL, NULL, NULL, 7, 0.00, 825705.00, 825705.00, 0.00, 0.00, '2026-09-28 09:01:37', '2026-09-28 09:01:37'),
(11, 12, NULL, NULL, NULL, 7, 0.00, 98800.00, 98800.00, 0.00, 0.00, '2026-09-28 09:02:28', '2026-09-28 09:02:28'),
(12, 14, NULL, NULL, NULL, 7, 0.00, 1753510.00, 1753510.00, 0.00, 0.00, '2026-09-28 09:05:25', '2026-09-28 09:05:25'),
(13, 1, NULL, NULL, NULL, 1, 267392.00, 267492.00, 267392.00, 100.00, 0.00, '2026-09-29 04:55:00', '2026-09-29 04:55:00'),
(14, 1, 'Sale Delete', '1', 'Sale Deleted - Invoice #INV-0001', 7, 267492.00, 267392.00, 267492.00, 0.00, 100.00, '2026-09-29 09:30:42', '2026-09-29 09:30:42'),
(15, 23, NULL, NULL, NULL, 1, 0.00, 12000.00, 0.00, 12000.00, 0.00, '2026-10-03 07:19:20', '2026-10-03 07:19:20'),
(16, 34, NULL, NULL, NULL, 7, 0.00, 12120.00, 0.00, 12120.00, 0.00, '2026-10-03 07:27:06', '2026-10-03 07:27:06'),
(17, 23, 'Sale Delete', '3', 'Sale Deleted - Invoice #INV-0003', 7, 12000.00, 0.00, 12000.00, 0.00, 12000.00, '2026-10-03 07:28:15', '2026-10-03 07:28:15'),
(18, 34, 'Sale Delete', '4', 'Sale Deleted - Invoice #INV-0004', 7, 12120.00, 0.00, 12120.00, 0.00, 12120.00, '2026-10-03 07:28:17', '2026-10-03 07:28:17'),
(19, 12, NULL, NULL, NULL, 9, 98800.00, 1294337.50, 98800.00, 1195537.50, 0.00, '2026-10-06 08:24:25', '2026-10-06 08:24:25'),
(20, 12, 'Sale Delete', '6', 'Sale Deleted - Invoice #INV-0006', 9, 1294337.50, 294337.51, 1294337.50, 0.00, 999999.99, '2026-10-06 08:49:41', '2026-10-06 08:49:41'),
(21, 12, NULL, NULL, NULL, 9, 294337.51, 4390087.51, 98800.00, 4095750.00, 0.00, '2026-10-06 08:51:15', '2026-10-06 08:51:15'),
(22, 29, NULL, NULL, NULL, 7, 0.00, 682500.00, 0.00, 682500.00, 0.00, '2026-10-07 08:35:54', '2026-10-07 08:35:54'),
(23, 29, NULL, NULL, NULL, 7, 682500.00, 1365000.00, 0.00, 682500.00, 0.00, '2026-10-07 08:37:26', '2026-10-07 08:37:26'),
(24, 12, NULL, NULL, NULL, 7, 4390087.51, 5706337.51, 98800.00, 1316250.00, 0.00, '2026-10-07 08:49:44', '2026-10-07 08:49:44'),
(25, 12, 'Sale Delete', '10', 'Sale Deleted - Invoice #INV-0010', 7, 5706337.51, 4706337.52, 5706337.51, 0.00, 999999.99, '2026-10-07 08:53:45', '2026-10-07 08:53:45'),
(26, 29, 'Sale Delete', '9', 'Sale Deleted - Invoice #INV-0009', 7, 1365000.00, 682500.00, 1365000.00, 0.00, 682500.00, '2026-10-07 08:53:56', '2026-10-07 08:53:56'),
(30, 12, 'Sale Delete', '15', 'Sale Deleted - Invoice #INV-0015', 7, 4707687.52, 4707237.52, 4707687.52, 0.00, 450.00, '2026-10-09 03:07:55', '2026-10-09 03:07:55'),
(31, 29, NULL, NULL, NULL, 7, 683130.00, 1092630.00, 0.00, 409500.00, 0.00, '2026-10-09 03:08:54', '2026-10-09 03:08:54'),
(32, 29, 'Sale Delete', '16', 'Sale Deleted - Invoice #INV-0016', 7, 1092630.00, 683130.00, 1092630.00, 0.00, 409500.00, '2026-10-09 03:09:24', '2026-10-09 03:09:24'),
(33, 29, 'Sale Delete', '14', 'Sale Deleted - Invoice #INV-0014', 7, 683130.00, 682500.00, 683130.00, 0.00, 630.00, '2026-10-09 03:09:31', '2026-10-09 03:09:31'),
(34, 12, 'Sale Delete', '13', 'Sale Deleted - Invoice #INV-0013', 7, 4707237.52, 4705887.52, 4707237.52, 0.00, 1350.00, '2026-10-09 04:07:43', '2026-10-09 04:07:43'),
(35, 29, 'Sale Delete', '8', 'Sale Deleted - Invoice #INV-0008', 7, 682500.00, 0.00, 682500.00, 0.00, 682500.00, '2026-10-09 04:08:10', '2026-10-09 04:08:10'),
(36, 12, 'Sale Delete', '7', 'Sale Deleted - Invoice #INV-0007', 7, 4705887.52, 3705887.53, 4705887.52, 0.00, 999999.99, '2026-10-13 02:08:03', '2026-10-13 02:08:03'),
(37, 1, NULL, NULL, NULL, 7, 267392.00, 2250.00, 267392.00, 2250.00, 0.00, '2026-10-13 02:25:16', '2026-10-13 02:25:16'),
(38, 1, 'Sale Delete', '17', 'Sale Deleted - Invoice #INV-0017', 7, 2250.00, 0.00, 2250.00, 0.00, 2250.00, '2026-10-13 02:29:19', '2026-10-13 02:29:19'),
(39, 1, NULL, NULL, NULL, 7, 0.00, 1228500.00, 267392.00, 1228500.00, 0.00, '2026-10-13 06:22:40', '2026-10-13 06:22:40'),
(40, 1, 'Sale Delete', '18', 'Sale Deleted - Invoice #INV-0018', 7, 1228500.00, 228500.01, 1228500.00, 0.00, 999999.99, '2026-10-13 06:24:56', '2026-10-13 06:24:56'),
(41, 23, NULL, NULL, NULL, 7, 0.00, 260400.00, 0.00, 260400.00, 0.00, '2026-10-14 02:02:55', '2026-10-14 02:02:55'),
(42, 23, 'Sale Delete', '19', 'Sale Deleted - Invoice #INV-0019', 7, 260400.00, 0.00, 260400.00, 0.00, 260400.00, '2026-10-14 02:07:31', '2026-10-14 02:07:31'),
(43, 109, 'Sale', '20', 'Sale Invoice #INV-0020', 9, 0.00, 6250.00, 0.00, 7250.00, 1000.00, '2026-10-14 10:04:50', '2026-10-14 10:04:50'),
(44, 109, 'Sale Update', '20', 'Sale Update Invoice #INV-0020', 7, 6250.00, 301150.00, 0.00, 294900.00, 0.00, '2026-10-14 10:04:50', '2026-10-14 10:04:50'),
(45, 109, 'Sale Update', '20', 'Sale Update Invoice #INV-0020', 7, 301150.00, 596050.00, 0.00, 294900.00, 0.00, '2026-10-14 10:04:50', '2026-10-14 10:04:50'),
(47, 35, NULL, NULL, NULL, 7, 0.00, 1451250.00, 0.00, 1451250.00, 0.00, '2026-10-20 02:21:32', '2026-10-21 02:48:40'),
(51, 109, 'Sale Update', '20', 'Sale Update Invoice #INV-0020', 7, 596050.00, 629950.00, 0.00, 33900.00, 0.00, '2026-10-14 10:04:50', '2026-10-14 10:04:50'),
(52, 109, 'Sale Update', '20', 'Sale Update Invoice #INV-0020', 7, 629950.00, 37950.00, 0.00, 0.00, 592000.00, '2026-10-14 10:04:50', '2026-10-14 10:04:50'),
(53, 109, 'Sale Update', '20', 'Sale Update Invoice #INV-0020', 7, 37950.00, 33900.00, 0.00, 0.00, 4050.00, '2026-10-14 10:04:50', '2026-10-14 10:04:50'),
(54, 1, 'Sale', '24', 'Sale Invoice #INV-0024', 7, 228500.01, 257500.01, 267392.00, 29000.00, 0.00, '2026-10-21 02:29:57', '2026-10-21 02:29:57');

-- --------------------------------------------------------

--
-- Table structure for table `customer_opening_balance_histories`
--

CREATE TABLE `customer_opening_balance_histories` (
  `id` bigint UNSIGNED NOT NULL,
  `customer_id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `old_opening_balance` decimal(15,2) NOT NULL DEFAULT '0.00',
  `new_opening_balance` decimal(15,2) NOT NULL DEFAULT '0.00',
  `resulting_closing_balance` decimal(15,2) NOT NULL DEFAULT '0.00',
  `remarks` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `customer_opening_balance_histories`
--

INSERT INTO `customer_opening_balance_histories` (`id`, `customer_id`, `user_id`, `old_opening_balance`, `new_opening_balance`, `resulting_closing_balance`, `remarks`, `created_at`, `updated_at`) VALUES
(1, 127, 7, 0.00, 20000.00, 20000.00, 'Opening balance updated via Edit Customer', '2026-10-14 03:36:10', '2026-10-14 03:36:10');

-- --------------------------------------------------------

--
-- Table structure for table `customer_payments`
--

CREATE TABLE `customer_payments` (
  `id` bigint UNSIGNED NOT NULL,
  `customer_id` bigint UNSIGNED NOT NULL,
  `admin_or_user_id` bigint UNSIGNED NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `payment_method` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `payment_date` date DEFAULT NULL,
  `note` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `customer_remaining`
--

CREATE TABLE `customer_remaining` (
  `id` bigint UNSIGNED NOT NULL,
  `sale_id` bigint UNSIGNED NOT NULL,
  `customer_id` bigint UNSIGNED DEFAULT NULL,
  `sub_customer_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'For walking customers without a customer record',
  `product_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `remaining_qty` decimal(12,4) NOT NULL DEFAULT '0.0000',
  `unit` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `item_code` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `product_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('pending','partial','completed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `notes` text COLLATE utf8mb4_unicode_ci,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `last_gatepass_id` bigint UNSIGNED DEFAULT NULL,
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `updated_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `damaged_stocks`
--

CREATE TABLE `damaged_stocks` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `is_part` tinyint(1) NOT NULL DEFAULT '0',
  `part_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `quantity` decimal(12,3) NOT NULL DEFAULT '0.000',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `damaged_stock_transfers`
--

CREATE TABLE `damaged_stock_transfers` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `is_part` tinyint(1) NOT NULL DEFAULT '0',
  `part_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `quantity` decimal(12,3) NOT NULL,
  `to_warehouse_id` bigint UNSIGNED NOT NULL,
  `remarks` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `expense_vouchers`
--

CREATE TABLE `expense_vouchers` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `evid` text COLLATE utf8mb4_unicode_ci,
  `entry_date` text COLLATE utf8mb4_unicode_ci,
  `type` text COLLATE utf8mb4_unicode_ci,
  `party_id` text COLLATE utf8mb4_unicode_ci,
  `tel` text COLLATE utf8mb4_unicode_ci,
  `party_amount` text COLLATE utf8mb4_unicode_ci,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `narration_id` text COLLATE utf8mb4_unicode_ci,
  `row_account_head` text COLLATE utf8mb4_unicode_ci,
  `row_account_id` text COLLATE utf8mb4_unicode_ci,
  `amount` text COLLATE utf8mb4_unicode_ci,
  `total_amount` text COLLATE utf8mb4_unicode_ci,
  `processed` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `inward_gatepasses`
--

CREATE TABLE `inward_gatepasses` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED NOT NULL,
  `vendor_id` bigint UNSIGNED NOT NULL,
  `purchase_id` bigint UNSIGNED DEFAULT NULL,
  `purchase_order_id` bigint UNSIGNED DEFAULT NULL,
  `gatepass_date` date DEFAULT NULL,
  `gatepass_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `note` text COLLATE utf8mb4_unicode_ci,
  `transport_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `driver_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `driver_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dispatch_date` date DEFAULT NULL,
  `delivery_challan_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `freight_charges` decimal(12,2) DEFAULT '0.00',
  `freight_vendor_id` bigint UNSIGNED DEFAULT NULL,
  `bilty_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('pending','linked','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `inward_gatepass_items`
--

CREATE TABLE `inward_gatepass_items` (
  `id` bigint UNSIGNED NOT NULL,
  `inward_gatepass_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `color` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `qty` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `packing_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `packing_qty` decimal(10,2) DEFAULT NULL,
  `item_per_piece` decimal(15,2) DEFAULT NULL,
  `piece_per_pack` decimal(10,2) DEFAULT NULL,
  `loose_piece` decimal(10,2) DEFAULT NULL,
  `unit` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `journal_vouchers`
--

CREATE TABLE `journal_vouchers` (
  `id` bigint UNSIGNED NOT NULL,
  `jvid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `voucher_date` date NOT NULL,
  `entry_date` date NOT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `debit_party_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `debit_party_id` bigint UNSIGNED DEFAULT NULL,
  `credit_party_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `credit_party_id` bigint UNSIGNED DEFAULT NULL,
  `amount` decimal(15,2) NOT NULL DEFAULT '0.00',
  `narration_id` text COLLATE utf8mb4_unicode_ci,
  `reference_no` text COLLATE utf8mb4_unicode_ci,
  `status` enum('draft','posted') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'posted',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int UNSIGNED NOT NULL,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2014_10_12_000000_create_users_table', 1),
(2, '2014_10_12_100000_create_password_reset_tokens_table', 1),
(3, '2019_08_19_000000_create_failed_jobs_table', 1),
(4, '2019_12_14_000001_create_personal_access_tokens_table', 1),
(5, '2025_04_12_enhance_vendor_ledgers_transactions', 1),
(6, '2025_07_18_203013_create_categories_table', 1),
(7, '2025_07_18_215154_create_brands_table', 1),
(8, '2025_07_18_220702_create_units_table', 1),
(9, '2025_07_18_231906_create_subcategories_table', 1),
(10, '2025_07_19_074903_create_products_table', 1),
(11, '2025_07_20_220859_create_vendors_table', 1),
(12, '2025_07_20_220905_create_warehouses_table', 1),
(13, '2025_07_20_232951_create_branches_table', 1),
(14, '2025_07_21_125354_create_customers_table', 1),
(15, '2025_07_21_135411_add_status_to_customers_table', 1),
(16, '2025_07_21_181654_create_zones_table', 1),
(17, '2025_07_21_185626_create_sales_officers_table', 1),
(18, '2025_07_21_195751_create_permission_tables', 1),
(19, '2025_07_21_203215_create_transports_table', 1),
(20, '2025_07_21_213504_create_purchases_table', 1),
(21, '2025_07_21_214736_add_urdu_fields_to_transports_table', 1),
(22, '2025_08_04_204958_create_chart_of_accounts_table', 1),
(23, '2025_08_09_220420_create_narrations_table', 1),
(24, '2025_08_09_231230_create_vouchers_table', 1),
(25, '2025_08_11_071804_add_barcode_path_to_products_table', 1),
(26, '2025_08_11_092258_add_missing_columns_to_products_table', 1),
(27, '2025_08_11_133922_add_brand_id_to_products_table', 1),
(28, '2025_08_13_225511_create_purchase_items_table', 1),
(29, '2025_08_13_225620_create_stocks_table', 1),
(30, '2025_08_17_213427_create_table_vendor_ledgers', 1),
(31, '2025_08_17_221914_create_vendor_payments_table', 1),
(32, '2025_08_17_222748_create_vendor_bilties_table', 1),
(33, '2025_08_17_225451_create_customer_ledgers_table', 1),
(34, '2025_08_17_225912_create_customer_payments_table', 1),
(35, '2025_08_18_000000_enhance_vendor_ledgers_transactions', 1),
(36, '2025_08_20_235830_create_sales_table', 1),
(37, '2025_08_22_122351_create_product_discounts_table', 1),
(38, '2025_08_22_213952_create_warehouse_stocks_table', 1),
(39, '2025_08_22_214859_create_stock_transfers_table', 1),
(40, '2025_08_28_223934_create_inward_gatepasses_table', 1),
(41, '2025_08_28_224111_create_inward_gatepass_items_table', 1),
(42, '2025_08_31_093412_create_productbookings_table', 1),
(43, '2025_08_31_221548_create_account_heads_table', 1),
(44, '2025_08_31_221604_create_accounts_table', 1),
(45, '2025_09_02_164836_create_purchase_returns_table', 1),
(46, '2025_09_02_164843_create_purchase_return_items_table', 1),
(47, '2025_09_02_185307_create_sales_returns_table', 1),
(48, '2025_09_10_181016_add_opening_balance_to_customer_ledgers_table', 1),
(49, '2025_09_13_012942_add_part_fields_to_products_table', 1),
(50, '2025_09_13_022223_create_product_boms_table', 1),
(51, '2025_09_13_022411_create_stock_movements_table', 1),
(52, '2025_09_13_055335_add_index_and_view_for_onhand', 1),
(53, '2025_09_26_220338_create_receipts_vouchers_table', 1),
(54, '2025_09_29_072352_create_payment_vouchers_table', 1),
(55, '2025_10_02_195901_create_expense_vouchers_table', 1),
(56, '2025_11_09_135454_add_is_auto_pluck_to_stock_movements_table', 1),
(57, '2025_11_09_135841_add_ref_uuid_to_stock_movements_table', 1),
(58, '2025_12_19_072030_create_package_types_table', 1),
(59, '2025_12_22_190616_add_columns_to_products_table', 1),
(60, '2026_01_01_000000_create_product_booking_items_table', 1),
(61, '2026_01_04_072526_create_sale_items_table', 1),
(62, '2026_01_05_000000_create_product_types_table', 1),
(63, '2026_01_05_add_finalization_columns_to_sales', 1),
(64, '2026_01_06_000000_add_type_id_to_products_table', 1),
(65, '2026_01_06_093608_add_is_posted_to_productbookings', 1),
(66, '2026_01_11_041825_add_status_to_product_bookings_table', 1),
(67, '2026_01_19_180034_add_debit_credit_to_customer_ledgers_table', 1),
(68, '2026_01_25_125055_add_processed_to_receipts_vouchers_table', 1),
(69, '2026_01_25_140000_add_processed_to_receipts_vouchers_table', 1),
(70, '2026_01_25_160000_add_booking_id_to_receipts_vouchers', 1),
(71, '2026_01_27_113246_create_modules_table', 1),
(72, '2026_01_29_120000_add_notify_me_to_sales_table', 1),
(73, '2026_01_31_create_notifications_table', 1),
(74, '2026_02_01_add_product_warehouse_to_notifications', 1),
(75, '2026_02_07_094740_remove_warehouse_id_from_stocks_table', 1),
(76, '2026_02_11_183654_add_no_credit_limit_to_customers_table', 1),
(77, '2026_02_12_144949_create_product_type_table', 1),
(78, '2026_02_17_191028_add_additional_discount_extra_charges_to_product_bookings_table', 1),
(79, '2026_02_20_082322_add_additional_discount_to_saleitems_table', 1),
(80, '2026_02_20_101500_add_discount_type_to_product_booking_items', 1),
(81, '2026_02_20_155945_warehouse_order', 1),
(82, '2026_02_21_213931_add_invoice_no_to_sale_items_table', 1),
(83, '2026_02_22_210156_add_Branch_id_to_users_table', 1),
(84, '2026_02_23_200005_add_branch_id_to_customers_table', 1),
(85, '2026_02_26_120000_create_outward_gatepasses_table', 1),
(86, '2026_02_26_130000_add_fields_to_outward_gatepasses', 1),
(87, '2026_02_26_140000_add_items_to_warehouse_orders', 1),
(88, '2026_02_26_141000_create_warehouse_order_items_table', 1),
(89, '2026_02_27_100000_add_billty_and_prepared_to_outward_gatepasses', 1),
(90, '2026_02_27_120000_add_packing_notes_to_outward_gatepasses', 1),
(91, '2026_03_03_000001_add_invoice_counter_to_branches', 1),
(92, '2026_03_03_000002_add_branch_id_to_sales', 1),
(93, '2026_03_04_000001_add_branch_id_to_productbookings_and_items', 1),
(94, '2026_03_07_150000_add_customer_name_to_productbookings_table', 1),
(95, '2026_03_09_000000_create_branch_warehouse_table', 1),
(96, '2026_03_14_000001_fix_sale_items_branch_id', 1),
(97, '2026_03_14_000002_add_booking_counter_to_branches', 1),
(98, '2026_03_14_000003_fix_product_booking_items_invoice_no', 1),
(99, '2026_03_14_101500_fix_booking_counters', 1),
(100, '2026_03_14_102000_comprehensive_booking_counter_fix', 1),
(101, '2026_03_14_103000_add_sale_id_to_receipts_vouchers', 1),
(102, '2026_03_15_093811_add_branch_fields_to_stock_transfers_table', 1),
(103, '2026_03_17_make_from_warehouse_id_nullable', 1),
(104, '2026_03_22_001_create_stock_requests_table', 1),
(105, '2026_03_22_002_create_stock_request_items_table', 1),
(106, '2026_03_22_003_populate_branch_accounts_table', 1),
(107, '2026_03_22_004_populate_branch_transactions_table', 1),
(108, '2026_03_22_005_enhance_stock_transfers_for_approval', 1),
(109, '2026_03_22_006_create_vouchers_table', 1),
(110, '2026_03_27_104042_create_sale_postings_table', 1),
(111, '2026_03_29_000002_add_status_to_sales', 1),
(112, '2026_03_30_000002_add_sale_id_to_warehouse_orders', 1),
(113, '2026_03_30_000003_add_status_to_outward_gatepasses', 1),
(114, '2026_03_30_000004_create_stock_holds_table', 1),
(115, '2026_03_30_215535_add_destination_fields_to_stock_request_items', 1),
(116, '2026_04_01_144600_make_branch_id_nullable_in_users_table', 1),
(117, '2026_04_03_add_branch_id_to_accounts_table', 1),
(118, '2026_04_03_add_branch_id_to_products_table', 1),
(119, '2026_04_04_000001_add_dc_counter_to_branches', 1),
(120, '2026_04_04_000002_create_customer_remaining_table', 1),
(121, '2026_04_04_000003_make_customer_id_nullable_in_customer_remaining', 1),
(122, '2026_04_04_000004_add_booking_id_to_sales', 1),
(123, '2026_04_09_add_transport_receipt_to_outward_gatepasses', 1),
(124, '2026_04_12_000001_create_vendor_remaining_table', 1),
(125, '2026_04_12_000002_add_columns_to_inward_gatepasses_table', 1),
(126, '2026_04_12_add_purchase_counter_to_branches', 1),
(127, '2026_04_13_add_fields_to_outward_gatepasses', 1),
(128, '2026_04_14_add_audit_columns_to_customer_remaining', 1),
(129, '2026_04_14_add_completion_status_to_products', 1),
(130, '2026_04_19_100000_assign_default_units_to_products', 1),
(131, '2026_04_19_120000_add_gatepass_number_to_outward_gatepasses', 1),
(132, '2026_04_19_121624_add_delivery_location_type_to_sale_items', 1),
(133, '2026_04_19_121815_make_warehouse_id_nullable_in_warehouse_orders', 1),
(134, '2026_04_19_130000_add_branch_based_gatepass_counter', 1),
(135, '2026_04_20_000001_add_warehouse_id_to_purchase_items_table', 1),
(136, '2026_04_20_000001_create_branch_product_codes_table', 1),
(137, '2026_04_20_000002_add_transport_name_to_purchases_table', 1),
(138, '2026_04_21_add_branch_id_to_stock_movements', 1),
(139, '2026_04_21_add_delivery_tracking_to_warehouse_orders', 1),
(140, '2026_04_26_052722_create_user_warehouses_table', 1),
(141, '2026_04_26_200000_add_branch_id_to_user_warehouses_table', 1),
(142, '2026_04_27_000000_add_transport_fields_to_inward_gatepasses', 1),
(143, '2026_05_02_120001_create_purchase_orders_table', 1),
(144, '2026_05_02_120002_create_purchase_order_items_table', 1),
(145, '2026_05_02_120003_add_purchase_order_id_to_inward_gatepasses_table', 1),
(146, '2026_05_02_120004_add_po_counter_to_branches_table', 1),
(147, '2026_05_04_000000_add_packing_details_to_inward_gatepass_items_table', 1),
(148, '2026_05_05_134500_add_packing_fields_to_inward_gatepass_items', 1),
(149, '2026_05_05_155800_update_accounts_account_code_unique_constraint', 1),
(150, '2026_05_07_000001_add_branch_id_to_vendor_ledgers_table', 1),
(151, '2026_05_07_000002_add_branch_id_to_vendors_table', 1),
(152, '2026_05_08_000001_add_vendor_name_to_purchases_table', 1),
(153, '2026_05_08_000002_make_warehouse_id_nullable_in_purchases', 1),
(154, '2026_05_08_000003_add_packing_columns_to_purchase_items', 1),
(155, '2026_05_08_100000_create_account_ledger_entries_table', 1),
(156, '2026_05_09_140000_increase_discount_percent_precision', 1),
(157, '2026_05_09_150000_fix_discount_defaults', 1),
(158, '2026_05_10_000001_make_vendor_id_nullable_in_purchases', 1),
(159, '2026_05_10_173000_add_purchase_type_to_purchases_table', 1),
(160, '2026_05_10_190600_add_salesman_id_to_sales_and_bookings', 1),
(161, '2026_05_11_000001_add_company_and_brands_to_vendors_table', 1),
(162, '2026_05_11_184500_add_color_to_procurement_items_tables', 1),
(163, '2026_05_14_000000_add_performance_indexes', 1),
(164, '2026_05_14_162600_add_warehouse_id_to_purchase_orders_table', 1),
(165, '2026_06_01_111909_add_purchase_id_to_purchase_returns_table', 1),
(166, '2026_06_19_000001_create_complaints_table', 1),
(167, '2026_06_19_000002_create_complaint_home_services_table', 1),
(168, '2026_06_19_000003_create_complaint_status_logs_table', 1),
(169, '2026_06_30_000001_create_journal_vouchers_table', 1),
(170, '2026_07_01_000001_add_part_columns_to_complaints_table', 1),
(171, '2026_07_01_000002_create_complaint_replacements_and_damaged_stocks_tables', 1),
(172, '2026_07_01_000003_add_repair_price_to_complaints_table', 1),
(173, '2026_07_01_000004_update_replacements_for_claim_slips', 1),
(174, '2026_07_01_000005_add_part_columns_to_complaint_replacements', 1),
(175, '2026_07_01_111931_add_collect_damaged_to_complaint_replacements', 1),
(176, '2026_07_02_070245_make_source_location_columns_nullable_in_complaint_replacements', 1),
(177, '2026_07_02_071930_add_part_columns_to_damaged_stocks_tables', 1),
(178, '2026_07_07_120000_add_receiving_proof_to_payment_vouchers_table', 1),
(179, '2026_08_10_162401_add_branch_id_to_notifications_table', 1),
(180, '2026_08_10_173900_add_inter_branch_fields_to_vouchers_table', 1),
(181, '2026_08_14_100510_add_tracking_columns_to_customer_ledgers', 1),
(182, '2026_08_14_101450_add_status_to_vouchers_tables', 1),
(183, '2026_08_14_112632_add_freight_vendor_id_to_inward_gatepasses_table', 1),
(184, '2026_08_19_073257_add_branch_id_to_receipts_vouchers_table', 1),
(185, '2026_08_19_081741_add_account_ids_to_vouchers_table', 1),
(186, '2026_08_28_000001_add_branch_id_to_sales_officers_table', 1),
(187, '2026_09_22_000000_add_item_name_urdu_to_products_table', 1),
(188, '2026_09_26_000000_create_sale_settings_table', 1),
(189, '2026_09_29_124523_add_is_finalized_to_productbookings', 2),
(190, '2026_10_02_000001_add_delivery_tracking_to_bookings', 3),
(191, '2026_10_02_000002_add_expense_account_id_to_outward_gatepasses', 3),
(192, '2026_10_07_100000_add_watt_to_sale_items_table', 4),
(193, '2026_10_10_100000_create_customer_opening_balance_histories_table', 5),
(194, '2026_10_10_110000_add_resulting_closing_balance_to_customer_opening_balance_histories_table', 5),
(195, '2026_10_10_120000_create_account_edit_histories_table', 5),
(196, '2026_10_12_210500_add_branch_id_to_expense_vouchers_table', 6),
(197, '2026_10_13_000001_add_watt_and_warehouse_mode_to_sale_settings_table', 6),
(198, '2026_10_13_000002_add_watt_to_product_booking_items_table', 6),
(199, '2026_10_14_160000_update_branch_id_default_in_sales_officers_table', 7),
(200, '2026_10_15_142555_add_branch_id_and_processed_to_payment_vouchers_table', 8),
(201, '2026_10_16_193000_make_hs_code_nullable_in_products_table', 9),
(202, '2026_10_17_210000_add_party_amount_to_voucher_tables', 9),
(203, '2026_10_18_060000_add_invoice_customization_to_sale_settings', 9),
(204, '2026_10_19_180000_add_processed_to_expense_vouchers_table', 10),
(205, '2026_10_20_123129_add_opening_date_to_accounts_table', 11),
(206, '2026_10_21_030000_repair_hs_receivable_ledger_data', 12);

-- --------------------------------------------------------

--
-- Table structure for table `model_has_permissions`
--

CREATE TABLE `model_has_permissions` (
  `permission_id` bigint UNSIGNED NOT NULL,
  `model_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `model_has_permissions`
--

INSERT INTO `model_has_permissions` (`permission_id`, `model_type`, `model_id`) VALUES
(180, 'App\\Models\\User', 7),
(180, 'App\\Models\\User', 9),
(180, 'App\\Models\\User', 10),
(180, 'App\\Models\\User', 12);

-- --------------------------------------------------------

--
-- Table structure for table `model_has_roles`
--

CREATE TABLE `model_has_roles` (
  `role_id` bigint UNSIGNED NOT NULL,
  `model_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `model_has_roles`
--

INSERT INTO `model_has_roles` (`role_id`, `model_type`, `model_id`) VALUES
(1, 'App\\Models\\User', 1),
(1, 'App\\Models\\User', 2),
(2, 'App\\Models\\User', 3),
(1, 'App\\Models\\User', 6),
(1, 'App\\Models\\User', 7),
(2, 'App\\Models\\User', 7),
(3, 'App\\Models\\User', 7),
(4, 'App\\Models\\User', 7),
(5, 'App\\Models\\User', 7),
(6, 'App\\Models\\User', 7),
(7, 'App\\Models\\User', 7),
(8, 'App\\Models\\User', 7),
(8, 'App\\Models\\User', 8),
(1, 'App\\Models\\User', 9),
(8, 'App\\Models\\User', 9),
(1, 'App\\Models\\User', 10),
(8, 'App\\Models\\User', 10),
(8, 'App\\Models\\User', 11),
(1, 'App\\Models\\User', 12),
(8, 'App\\Models\\User', 12),
(8, 'App\\Models\\User', 13),
(2, 'App\\Models\\User', 14);

-- --------------------------------------------------------

--
-- Table structure for table `modules`
--

CREATE TABLE `modules` (
  `id` bigint UNSIGNED NOT NULL,
  `module_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `modules`
--

INSERT INTO `modules` (`id`, `module_name`, `created_at`, `updated_at`) VALUES
(1, 'product', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(2, 'product.discount', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(3, 'category', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(4, 'subcategory', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(5, 'brand', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(6, 'unit', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(7, 'purchase', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(8, 'purchase.return', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(9, 'inward.gatepass', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(10, 'warehouse', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(11, 'warehouse.stock', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(12, 'stock.transfer', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(13, 'stock', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(14, 'vendor', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(15, 'vendor.payments', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(16, 'vendor.bilties', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(17, 'sale', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(18, 'sale.delivery', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(19, 'sale.return', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(20, 'customer', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(21, 'customer.payments', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(22, 'customer.toggle', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(23, 'sales.officer', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(24, 'zone', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(25, 'booking', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(26, 'voucher', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(27, 'receipts.voucher', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(28, 'payment.voucher', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(29, 'expense.voucher', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(30, 'journal.voucher', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(31, 'chart.of.accounts', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(32, 'narration', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(33, 'report.item.stock', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(34, 'report.purchase', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(35, 'report.sale', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(36, 'report.customer.ledger', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(37, 'report.assembly', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(38, 'report.inventory.onhand', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(39, 'user', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(40, 'role', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(41, 'role.permission', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(42, 'permission', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(43, 'branch', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(44, 'general', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(45, 'warehouse.orders', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(46, 'generate Dc', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(47, 'find Dc', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(48, 'Branch Wise Permission', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(49, 'report.vendor.ledger', '2026-09-28 06:43:42', '2026-09-28 06:43:42');

-- --------------------------------------------------------

--
-- Table structure for table `narrations`
--

CREATE TABLE `narrations` (
  `id` bigint UNSIGNED NOT NULL,
  `expense_head` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `narration` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `booking_id` bigint UNSIGNED DEFAULT NULL,
  `sale_id` bigint UNSIGNED DEFAULT NULL,
  `customer_id` bigint UNSIGNED DEFAULT NULL,
  `product_id` bigint UNSIGNED DEFAULT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'booking_payment, sale_payment, etc',
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Notification title',
  `description` text COLLATE utf8mb4_unicode_ci COMMENT 'Detailed message',
  `notification_date` date NOT NULL COMMENT 'When notification should trigger',
  `sent_at` datetime DEFAULT NULL COMMENT 'When it was actually sent',
  `status` enum('pending','sent','dismissed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `outward_gatepasses`
--

CREATE TABLE `outward_gatepasses` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `gatepass_number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Formatted gatepass number like GP-0001',
  `order_id` bigint UNSIGNED DEFAULT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `dc_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `invoice_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customer_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `delivery_city` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('pending','in_transit','delivered') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `driver_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `items` json DEFAULT NULL,
  `issued_by` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `billty_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `billty_date` date DEFAULT NULL,
  `transporter` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `billty_amount` decimal(14,2) DEFAULT NULL,
  `transport_rent` decimal(14,2) DEFAULT NULL,
  `expense_account_id` bigint UNSIGNED DEFAULT NULL,
  `prepared_by` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `packing_notes` text COLLATE utf8mb4_unicode_ci,
  `transport_receipt_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `outward_gatepasses`
--

INSERT INTO `outward_gatepasses` (`id`, `branch_id`, `gatepass_number`, `order_id`, `warehouse_id`, `dc_no`, `invoice_no`, `customer_name`, `delivery_city`, `status`, `driver_name`, `vehicle_number`, `vehicle_type`, `items`, `issued_by`, `billty_no`, `billty_date`, `transporter`, `billty_amount`, `transport_rent`, `expense_account_id`, `prepared_by`, `remarks`, `packing_notes`, `transport_receipt_path`, `created_at`, `updated_at`) VALUES
(1, 4, 'GP-004-0001', 3, 4, 'DC-0003', 'INV-0005', NULL, NULL, 'delivered', 'SHAKEEL', 'CBD 8787', 'MAZDA', '[{\"qty\": 5, \"unit\": \"PCS\", \"brand\": \"CANADIAN\", \"amount\": 0, \"item_code\": \"C 645W\", \"product_id\": \"455\", \"product_name\": \"CANADIAN 645 WATTS\", \"retail_price\": 0}]', 'burhan', NULL, NULL, 'MAZDA', NULL, NULL, NULL, 'burhan', NULL, NULL, NULL, '2026-10-06 03:58:18', '2026-10-06 03:58:18'),
(2, 4, 'GP-004-0002', 8, NULL, 'DC-0007', 'INV-0011', NULL, NULL, 'delivered', NULL, NULL, NULL, '[{\"qty\": 2, \"unit\": \"PCS\", \"brand\": \"China\", \"amount\": 0, \"item_code\": \"AC 10HP\", \"product_id\": \"1\", \"product_name\": \"AIR CLEANER 10HP\", \"retail_price\": 0}]', 'admin', NULL, NULL, NULL, NULL, NULL, NULL, 'admin', NULL, NULL, NULL, '2026-10-07 09:28:22', '2026-10-07 09:38:08'),
(3, 4, 'GP-004-0003', 9, NULL, 'DC-0008', 'INV-0022', 'PAK CHINA KARACHI', NULL, 'delivered', NULL, NULL, NULL, '[{\"qty\": 20, \"unit\": \"PCS\", \"brand\": null, \"amount\": 0, \"item_code\": \"LONGI 645\", \"product_id\": \"454\", \"product_name\": \"LONGI HIMO X10 645 (BI)  WATTS\", \"retail_price\": 0}]', 'waqar', NULL, NULL, NULL, NULL, NULL, NULL, 'waqar', NULL, NULL, NULL, '2026-10-21 02:05:11', '2026-10-21 02:05:11');

-- --------------------------------------------------------

--
-- Table structure for table `package_types`
--

CREATE TABLE `package_types` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payment_vouchers`
--

CREATE TABLE `payment_vouchers` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT '1',
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `pvid` text COLLATE utf8mb4_unicode_ci,
  `receipt_date` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `entry_date` text COLLATE utf8mb4_unicode_ci,
  `type` text COLLATE utf8mb4_unicode_ci,
  `party_id` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tel` text COLLATE utf8mb4_unicode_ci,
  `party_amount` text COLLATE utf8mb4_unicode_ci,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `narration_id` text COLLATE utf8mb4_unicode_ci,
  `reference_no` text COLLATE utf8mb4_unicode_ci,
  `row_account_head` text COLLATE utf8mb4_unicode_ci,
  `row_account_id` text COLLATE utf8mb4_unicode_ci,
  `discount_value` text COLLATE utf8mb4_unicode_ci,
  `kg` text COLLATE utf8mb4_unicode_ci,
  `rate` text COLLATE utf8mb4_unicode_ci,
  `amount` text COLLATE utf8mb4_unicode_ci,
  `total_amount` text COLLATE utf8mb4_unicode_ci,
  `processed` tinyint(1) NOT NULL DEFAULT '0',
  `receiving_proof` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `permissions`
--

CREATE TABLE `permissions` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `permissions`
--

INSERT INTO `permissions` (`id`, `name`, `guard_name`, `created_at`, `updated_at`) VALUES
(1, 'product.view', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(2, 'product.create', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(3, 'product.edit', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(4, 'product.delete', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(5, 'product.barcode', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(6, 'product.assembly', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(7, 'product.discount.view', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(8, 'product.discount.create', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(9, 'product.discount.edit', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(10, 'product.discount.delete', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(11, 'product.discount.barcode', 'web', '2026-09-28 05:09:12', '2026-09-28 05:09:12'),
(12, 'category.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(13, 'category.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(14, 'category.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(15, 'category.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(16, 'subcategory.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(17, 'subcategory.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(18, 'subcategory.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(19, 'subcategory.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(20, 'brand.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(21, 'brand.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(22, 'brand.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(23, 'brand.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(24, 'unit.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(25, 'unit.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(26, 'unit.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(27, 'unit.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(28, 'purchase.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(29, 'purchase.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(30, 'purchase.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(31, 'purchase.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(32, 'purchase.invoice', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(33, 'purchase.return.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(34, 'purchase.return.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(35, 'purchase.return.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(36, 'purchase.return.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(37, 'purchase.order.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(38, 'purchase.order.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(39, 'purchase.order.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(40, 'purchase.order.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(41, 'inward.gatepass.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(42, 'inward.gatepass.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(43, 'inward.gatepass.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(44, 'inward.gatepass.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(45, 'outward.gatepass.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(46, 'outward.gatepass.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(47, 'outward.gatepass.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(48, 'outward.gatepass.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(49, 'outward.gatepass.print', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(50, 'sale.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(51, 'sale.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(52, 'sale.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(53, 'sale.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(54, 'sale.invoice', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(55, 'sale.receipt', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(56, 'sale.delivery.challan', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(57, 'sale.return.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(58, 'sale.return.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(59, 'sale.return.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(60, 'sale.return.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(61, 'booking.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(62, 'booking.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(63, 'booking.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(64, 'booking.invoice', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(65, 'booking.receipt', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(66, 'customer.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(67, 'customer.create', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(68, 'customer.edit', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(69, 'customer.delete', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(70, 'customer.ledger', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(71, 'customer.toggle.status', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(72, 'customer.payments.view', 'web', '2026-09-28 05:09:13', '2026-09-28 05:09:13'),
(73, 'customer.payments.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(74, 'customer.payments.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(75, 'customerremainingproducts.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(76, 'customerremainingproducts.view.all', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(77, 'vendor.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(78, 'vendor.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(79, 'vendor.edit', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(80, 'vendor.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(81, 'vendor.ledger', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(82, 'vendor.ledger.branch.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(83, 'vendor.payments.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(84, 'vendor.payments.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(85, 'vendor.payments.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(86, 'vendor.bilties.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(87, 'vendor.bilties.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(88, 'vendor.bilties.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(89, 'warehouse.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(90, 'warehouse.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(91, 'warehouse.edit', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(92, 'warehouse.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(93, 'warehouse.manage', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(94, 'warehouse.stock.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(95, 'warehouse.stock.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(96, 'warehouse.stock.edit', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(97, 'warehouse.stock.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(98, 'stock.adjust', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(99, 'warehouse.orders.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(100, 'warehouse.order.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(101, 'warehouse.order.edit', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(102, 'stock.transfer.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(103, 'stock.transfer.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(104, 'stock.transfer.edit', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(105, 'stock.transfer.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(106, 'stock.request.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(107, 'stock.request.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(108, 'stock.request.approve', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(109, 'stock.request.reject', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(110, 'voucher.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(111, 'receipts.voucher.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(112, 'receipts.voucher.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(113, 'receipts.voucher.print', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(114, 'receipts.voucher.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(115, 'payment.voucher.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(116, 'payment.voucher.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(117, 'payment.voucher.print', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(118, 'payment.voucher.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(119, 'expense.voucher.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(120, 'expense.voucher.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(121, 'expense.voucher.print', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(122, 'expense.voucher.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(123, 'journal.voucher.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(124, 'journal.voucher.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(125, 'journal.voucher.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(126, 'narration.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(127, 'narration.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(128, 'narration.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(129, 'inter.branch.voucher.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(130, 'inter.branch.voucher.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(131, 'inter.branch.voucher.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(132, 'chart.of.accounts.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(133, 'chart.of.accounts.create', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(134, 'chart.of.accounts.edit', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(135, 'chart.of.accounts.delete', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(136, 'branch.account.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(137, 'branch.ledger.view', 'web', '2026-09-28 05:09:14', '2026-09-28 05:09:14'),
(138, 'branch.ledger.report', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(139, 'report.item.stock.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(140, 'report.product.ledger.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(141, 'report.purchase.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(142, 'report.sale.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(143, 'report.customer.ledger.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(144, 'report.vendor.ledger.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(145, 'report.inventory.onhand.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(146, 'report.stock.hold.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(147, 'report.assembly.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(148, 'complaint.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(149, 'complaint.create', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(150, 'complaint.edit', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(151, 'complaint.delete', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(152, 'complaint.print', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(153, 'complaint.home_service', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(154, 'find Dc.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(155, 'generate Dc.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(156, 'sales.officer.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(157, 'sales.officer.create', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(158, 'sales.officer.edit', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(159, 'sales.officer.delete', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(160, 'zone.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(161, 'zone.create', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(162, 'zone.edit', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(163, 'zone.delete', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(164, 'user.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(165, 'user.create', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(166, 'user.edit', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(167, 'user.delete', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(168, 'role.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(169, 'role.create', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(170, 'role.edit', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(171, 'role.delete', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(172, 'role.permission.update', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(173, 'permission.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(174, 'permission.create', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(175, 'permission.delete', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(176, 'management.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(177, 'branch.view', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(178, 'view dashboard', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(179, 'booking.delete', 'web', '2026-09-29 10:08:29', '2026-09-29 10:08:29'),
(180, 'branch:4:warehouse.stock.view', 'web', '2026-10-01 21:44:01', '2026-10-01 21:44:01');

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `productbookings`
--

CREATE TABLE `productbookings` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `invoice_no` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `manual_invoice` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `party_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customer_id` bigint UNSIGNED DEFAULT NULL,
  `salesman_id` bigint UNSIGNED DEFAULT NULL,
  `customer_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `product_id` bigint UNSIGNED DEFAULT NULL,
  `sub_customer` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `filer_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` text COLLATE utf8mb4_unicode_ci,
  `tel` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `quantity` text COLLATE utf8mb4_unicode_ci,
  `sub_total1` decimal(12,2) NOT NULL DEFAULT '0.00',
  `sub_total2` decimal(12,2) NOT NULL DEFAULT '0.00',
  `discount_percent` decimal(15,2) NOT NULL DEFAULT '0.00',
  `discount_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `additional_discount` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'Extra discount on order level',
  `extra_charges` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'Additional charges (shipping, tax, etc)',
  `previous_balance` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_balance` decimal(12,2) NOT NULL DEFAULT '0.00',
  `is_posted` tinyint(1) NOT NULL DEFAULT '0',
  `is_finalized` tinyint(1) NOT NULL DEFAULT '0',
  `posted_at` timestamp NULL DEFAULT NULL,
  `receipt1` decimal(12,2) NOT NULL DEFAULT '0.00',
  `receipt2` decimal(12,2) NOT NULL DEFAULT '0.00',
  `final_balance1` decimal(12,2) NOT NULL DEFAULT '0.00',
  `final_balance2` decimal(12,2) NOT NULL DEFAULT '0.00',
  `notify_me` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `delivery_status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `productbookings`
--

INSERT INTO `productbookings` (`id`, `branch_id`, `invoice_no`, `manual_invoice`, `party_type`, `customer_id`, `salesman_id`, `customer_name`, `product_id`, `sub_customer`, `filer_type`, `address`, `tel`, `remarks`, `quantity`, `sub_total1`, `sub_total2`, `discount_percent`, `discount_amount`, `additional_discount`, `extra_charges`, `previous_balance`, `total_balance`, `is_posted`, `is_finalized`, `posted_at`, `receipt1`, `receipt2`, `final_balance1`, `final_balance2`, `notify_me`, `created_at`, `updated_at`, `status`, `delivery_status`) VALUES
(24, 4, 'BINV-0023', NULL, 'credit', 35, NULL, NULL, NULL, NULL, NULL, 'KARACHI', NULL, NULL, '0', 1451250.00, 1451250.00, 0.00, 0.00, 0.00, 0.00, 315900.00, 1767150.00, 0, 0, NULL, 0.00, 0.00, 0.00, 0.00, 0, '2026-10-20 02:21:14', '2026-10-21 02:48:29', 'draft', 'pending'),
(25, 4, 'BINV-0024', NULL, 'walking', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '0', 10000.00, 10000.00, 0.00, 0.00, 0.00, 0.00, 0.00, 10000.00, 0, 0, NULL, 0.00, 0.00, 0.00, 0.00, 0, '2026-10-20 09:04:16', '2026-10-20 09:05:53', 'draft', 'pending');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `creater_id` text COLLATE utf8mb4_unicode_ci,
  `category_id` text COLLATE utf8mb4_unicode_ci,
  `sub_category_id` text COLLATE utf8mb4_unicode_ci,
  `brand_id` bigint UNSIGNED DEFAULT NULL,
  `is_part` tinyint(1) NOT NULL DEFAULT '0',
  `is_assembled` tinyint(1) NOT NULL DEFAULT '0',
  `completion_status` enum('profile_only','complete') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'profile_only',
  `item_code` text COLLATE utf8mb4_unicode_ci,
  `unit_id` text COLLATE utf8mb4_unicode_ci,
  `item_name` text COLLATE utf8mb4_unicode_ci,
  `item_name_urdu` text COLLATE utf8mb4_unicode_ci,
  `color` text COLLATE utf8mb4_unicode_ci,
  `price` text COLLATE utf8mb4_unicode_ci,
  `alert_quantity` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `barcode_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `initial_stock` text COLLATE utf8mb4_unicode_ci,
  `wholesale_price` text COLLATE utf8mb4_unicode_ci,
  `image` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `model` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `hs_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pack_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pack_qty` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `piece_per_pack` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `loose_piece` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type_id` bigint UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `branch_id`, `creater_id`, `category_id`, `sub_category_id`, `brand_id`, `is_part`, `is_assembled`, `completion_status`, `item_code`, `unit_id`, `item_name`, `item_name_urdu`, `color`, `price`, `alert_quantity`, `created_at`, `updated_at`, `deleted_at`, `barcode_path`, `initial_stock`, `wholesale_price`, `image`, `model`, `hs_code`, `pack_type`, `pack_qty`, `piece_per_pack`, `loose_piece`, `type_id`) VALUES
(1, 4, '7', '1', '3', 21, 1, 1, 'complete', 'AC 10HP', '1', 'AIR CLEANER 10HP', 'ائیر کلینر   چائینہ  1OHP', NULL, '0', 0, '2026-09-28 08:45:21', '2026-10-07 09:31:22', NULL, '10000001', '10', '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(2, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'AC 295', '1', 'AIR CLEANER 295', 'ائیر کلینر  چائینہ   295', NULL, '0', 0, '2026-09-28 08:48:06', '2026-09-29 02:17:03', NULL, '10000002', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(3, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'AC 4HP C', '1', 'AIR CLEANER 4HP (COMP)', 'ائیر کلینر    مکمل  4HP', NULL, '0', 0, '2026-09-28 08:50:02', '2026-09-29 02:17:44', NULL, '10000003', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(4, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'AC 6HP', '1', 'AIR CLEANER 6HP', 'ائیر کلینر   چائینہ  R175', NULL, '0', 0, '2026-09-28 08:51:34', '2026-09-29 02:18:47', NULL, '10000004', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(5, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'AC 6HP C', '1', 'AIR CLEANER 6HP (COMP)', 'ائیر کلینر   مکمل  R175', NULL, '0', 0, '2026-09-28 08:53:06', '2026-09-29 02:19:19', NULL, '10000005', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(6, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'AC K4100', '1', 'AIR CLEANER K4100', 'ائیر کلینر   چائینہ  K4100', NULL, '0', 0, '2026-09-28 08:54:20', '2026-09-29 02:20:00', NULL, '10000006', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(7, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'AC LR4105', '1', 'AIR CLEANER LR4105', 'ائیر کلینر چائینہ  LR4105', NULL, '0', 0, '2026-09-28 08:55:27', '2026-09-29 02:20:53', NULL, '10000007', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(8, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'AC LR6105', '1', 'AIR CLEANER LR6105', 'ائیر کلینر چائینہ LR6105', NULL, '0', 0, '2026-09-28 08:56:46', '2026-09-29 02:21:33', NULL, '10000008', NULL, '0', NULL, 'LR6105', '8409-9999', 'Standard', '0', '0', '0', 1),
(9, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACB 4HP', '1', 'AIR CLEANER BEND 4HP', 'ائیر کلینر بینڈ چائینہ 4HP', NULL, '0', 0, '2026-09-28 09:01:08', '2026-09-29 02:22:45', NULL, '10000009', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(10, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACB 6HP', '1', 'AIR CLEANER BEND 6HP', 'ائیرکلینر بینڈ چائینہ R175', NULL, '0', 0, '2026-09-28 09:02:29', '2026-09-29 02:28:29', NULL, '10000010', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(11, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACB 20DT', '1', 'AIR CLEANER BEND 20DT', 'ائیر کلینر بینڈ چائینہ 20DT', NULL, '0', 0, '2026-09-28 09:04:06', '2026-09-29 02:27:39', NULL, '10000011', NULL, '0', NULL, 'ZH1110', '8409-9999', 'Standard', '0', '0', '0', 1),
(12, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACB 20DF', '1', 'AIR CLEANER BEND 20DF', 'ائیر کلینر بینڈ چائینہ 20DF', NULL, '0', 0, '2026-09-28 09:05:26', '2026-09-29 02:27:59', NULL, '10000012', NULL, '0', NULL, 'S1110', '8409-9999', 'Standard', '0', '0', '0', 1),
(13, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACB K4100', '1', 'AIR CLEANER BEND K4100', 'ائیر کلینر بینڈ   K4100', NULL, '0', 0, '2026-09-28 09:09:21', '2026-09-29 02:27:13', NULL, '10000013', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(14, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'ACB SD1125', '1', 'AIR CLEANER BEND SD1125', 'ائیر کلینر     بنڈSD1125', NULL, '0', 0, '2026-09-28 09:10:41', '2026-09-28 09:10:41', NULL, '10000014', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(15, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'ACB SD1135', '1', 'AIR CLEANER BEND SD1135', 'ائیر کلینر     بنڈSD1135', NULL, '0', 0, '2026-09-28 09:11:39', '2026-09-28 09:11:39', NULL, '10000015', NULL, '0', NULL, 'SD1135', '8409-9999', 'Standard', '0', '0', '0', 1),
(16, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'ACB ZH1125', '1', 'AIR CLEANER BEND ZH1125', 'ائیر کلینر     بنڈZH1125', NULL, '0', 0, '2026-09-28 09:12:57', '2026-09-28 09:12:57', NULL, '10000016', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(17, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACF 6HP', '1', 'AIR CLEANER FILTER 6HP', 'ائیر کلینر فلٹر چائینہ گتہ R175', NULL, '0', 0, '2026-09-28 09:17:02', '2026-09-29 02:32:46', NULL, '10000017', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(18, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACF 6HP S', '1', 'AIR CLEANER FILTER 6HP (SILVER)', 'ائیر کلینر فلٹر چائینہ سلور R175', NULL, '0', 0, '2026-09-28 09:18:55', '2026-09-29 02:33:30', NULL, '10000018', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(19, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACF K4100', '1', 'AIR CLEANER FILTER K4100', 'ائیر کلینر فلٹر چائینہ K4100', NULL, '0', 0, '2026-09-28 09:21:53', '2026-09-29 02:34:25', NULL, '10000019', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(20, 4, '7', '1', '3', 22, 1, 1, 'profile_only', 'ACF K4100 L', '1', 'AIR CLEANER FILTER K4100 LOCAL', 'ائیر کلینر فلٹر لوکل K4100', NULL, '0', 0, '2026-09-28 09:24:01', '2026-09-29 02:35:18', NULL, '10000020', NULL, '0', NULL, 'K4100 L', '8409-9999', 'Standard', '0', '0', '0', 1),
(21, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACF LR4105', '1', 'AIR CLEANER FILTER LR4105', 'ائیر کلینر فلٹر چائینہ LR4105', NULL, '0', 0, '2026-09-28 09:25:01', '2026-09-29 02:36:34', NULL, '10000021', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(22, 4, '7', '1', '3', 22, 1, 1, 'profile_only', 'ACF LR4105 L', '1', 'AIR CLEANER FILTER LR4105 LOCAL', 'ائیر کلینر فلٹرلوکل LR4105', NULL, '0', 0, '2026-09-28 09:26:00', '2026-09-29 02:37:10', NULL, '10000022', NULL, '0', NULL, 'LR4105 L', '8409-9999', 'Standard', '0', '0', '0', 1),
(23, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'ACF 295', '1', 'AIR CLEANER FILTER 295', 'ائیر کلینر فلٹر چائینہ 295', NULL, '0', 0, '2026-09-28 09:27:11', '2026-09-29 02:38:11', NULL, '10000023', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(24, 4, '7', '1', '3', 22, 1, 1, 'profile_only', 'ACF 295 L', '1', 'AIR CLEANER FILTER 295 LOCAL', 'ائیر کلینر فلٹرلوکل  295', NULL, '0', 0, '2026-09-28 09:34:18', '2026-09-29 02:38:40', NULL, '10000024', NULL, '0', NULL, '295 L', '8409-9999', 'Standard', '0', '0', '0', 1),
(25, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'P MAKHI B', '1', 'PUMP MAKHI BREEK', 'پمپ مکھی  چائینہ باریک', NULL, '0', 0, '2026-09-29 05:09:15', '2026-09-30 06:11:01', NULL, '10000025', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(26, 4, '10', '1', '3', 4, 1, 1, 'profile_only', 'AM 4HP HB', '1', 'AUTOMIZER 4HP HB', 'آٹومائیزر HB 4HP', NULL, '0', 0, '2026-09-29 05:14:57', '2026-09-29 05:16:50', NULL, '10000026', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(27, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'AM 6HP HB', '1', 'AUTOMIZER 6HP HB', 'آٹومائیزر HB 6HP', NULL, '0', 0, '2026-09-29 05:16:14', '2026-09-29 05:16:14', NULL, '10000027', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(28, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'AM 4HP IJ', '1', 'AUTOMIZER 4HP IJ', 'آٹومائیزر IJ 4HP', NULL, '0', 0, '2026-09-29 05:18:26', '2026-09-29 05:18:26', NULL, '10000028', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(29, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'AM 6HP IJ', '1', 'AUTOMIZER 6HP IJ', 'آٹومائیزر IJ 6HP', NULL, '0', 0, '2026-09-29 05:20:05', '2026-09-29 05:20:05', NULL, '10000029', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(30, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'AM 10HP HB', '1', 'AUTOMIZER 10HP HB', 'آٹومائیزر HB 10HP', NULL, '0', 0, '2026-09-29 05:21:17', '2026-09-29 05:21:17', NULL, '10000030', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(31, 4, '10', '1', '3', 3, 1, 1, 'profile_only', 'AM 10HP IJ', '1', 'AUTOMIZER 10HP IJ', 'آٹومائیزر IJ 10HP', NULL, '0', 0, '2026-09-29 05:22:22', '2026-09-29 05:24:32', NULL, '10000031', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(32, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'AM 16DT HB', '1', 'AUTOMIZER 16DT HB', 'آٹومائیزر  HB 16DT', NULL, '0', 0, '2026-09-29 05:24:05', '2026-09-29 05:24:05', NULL, '10000032', NULL, '0', NULL, '16DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(33, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'AM 16HP HB', '1', 'AUTOMIZER 16HP HB', 'آٹومائیزر HB 16HP', NULL, '0', 0, '2026-09-29 05:25:45', '2026-09-29 05:25:45', NULL, '10000033', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(34, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'AM 16HP ZH', '1', 'AUTOMIZER 16HP ZH', 'آٹومائیزر ZH 16HP', NULL, '0', 0, '2026-09-29 05:28:12', '2026-09-29 05:28:12', NULL, '10000034', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(35, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'AM 16HP IJ', '2', 'AUTOMIZER 16HP IJ', 'آٹومائیزر IJ 16HP', NULL, '0', 0, '2026-09-29 05:29:09', '2026-09-29 05:29:09', NULL, '10000035', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(36, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'AM 16HP NTR', '1', 'AUTOMIZER 16HP NTR', 'آٹومائیزر NTR 16HP', NULL, '0', 0, '2026-09-29 05:30:06', '2026-09-29 05:30:06', NULL, '10000036', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(37, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'AM 18HP HB', '1', 'AUTOMIZER 18HP HB', 'آٹومائیزر HB 18HP', NULL, '0', 0, '2026-09-29 05:30:55', '2026-09-29 05:30:55', NULL, '10000037', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', NULL),
(38, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'AM 18HP ZH', '1', 'AUTOMIZER 18HP ZH', 'آٹومائیزر ZH 18HP', NULL, '0', 0, '2026-09-29 05:32:23', '2026-09-29 05:32:23', NULL, '10000038', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(39, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'AM 18HP NTR', '1', 'AUTOMIZER 18HP NTR', 'آٹومائیزر NTR 18HP', NULL, '0', 0, '2026-09-29 05:33:28', '2026-09-29 05:33:28', NULL, '10000039', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(40, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'AM 25HP ZH', '1', 'AUTOMIZER 25HP ZH', 'آٹومائیزر ZH 25HP', NULL, '0', 0, '2026-09-29 05:35:29', '2026-09-29 05:35:29', NULL, '10000040', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(41, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'AM 25HP NTR', '1', 'AUTOMIZER 25HP NTR', 'آٹومائیزر NTR 25HP', NULL, '0', 0, '2026-09-29 05:36:34', '2026-09-29 05:36:34', NULL, '10000041', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(42, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AM LR4105', '1', 'AUTOMIZER LR4105', 'آٹومائیزر LR4105', NULL, '0', 0, '2026-09-29 05:38:11', '2026-09-29 05:38:11', NULL, '10000042', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(43, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AIR COOLER K4100', '1', 'AIR COOLER K4100', 'ائیر کولر  K4100', NULL, '0', 0, '2026-09-29 08:32:43', '2026-09-29 08:32:43', NULL, '10000043', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(44, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMA 16HP', '1', 'AUTOMIZER ADJUSTER 16HP', 'آٹومائیزر ایڈجسٹر چائینہ 16HP', NULL, '0', 0, '2026-09-29 08:36:07', '2026-09-29 08:36:07', NULL, '10000044', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(45, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMA 18HP', '2', 'AUTOMIZER ADJUSTER 18HP', 'آٹومائیزر ایڈجسٹر چائینہ 18HP', NULL, '0', 0, '2026-09-29 08:36:59', '2026-09-29 08:36:59', NULL, '10000045', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(46, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMA 4HP', '1', 'AUTOMIZER ADJUSTER 4HP', 'آٹومائیزر ایڈجسٹر چائینہ 4HP', NULL, '0', 0, '2026-09-29 08:37:50', '2026-09-29 08:37:50', NULL, '10000046', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(47, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMA DT', '1', 'AUTOMIZER ADJUSTER DT', 'آٹومائیزر ایڈجسٹر چائینہ DT', NULL, '0', 0, '2026-09-29 08:38:59', '2026-09-29 08:38:59', NULL, '10000047', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(48, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMB 18HP BC', '1', 'AUTOMIZER BUSH 18HP BC', 'آٹومائیزر بش بغیر کالر 18HP', NULL, '0', 0, '2026-09-29 08:41:56', '2026-09-29 08:41:56', NULL, '10000048', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(49, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMB 18HP WC', '1', 'AUTOMIZER BUSH 18HP WC', 'آٹومائیزر بش کالر والا  18HP', NULL, '0', 0, '2026-09-29 08:43:54', '2026-09-29 08:43:54', NULL, '10000049', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(50, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMP 10HP', '1', 'AUTOMIZER PIPE 10HP', 'آٹومائیزر پائپ 10HP', NULL, '0', 0, '2026-09-29 08:45:43', '2026-09-29 08:45:43', NULL, '10000050', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(51, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMP 16DT', '1', 'AUTOMIZER PIPE 16DT', 'آٹومائیزر پائپ 16DT', NULL, '0', 0, '2026-09-29 08:46:38', '2026-09-29 08:46:38', NULL, '10000051', NULL, '0', NULL, '16DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(52, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMP 16HP', '1', 'AUTOMIZER PIPE 16HP', 'آٹومائیزر پائپ 16HP', NULL, '0', 0, '2026-09-29 08:49:02', '2026-09-29 08:49:02', NULL, '10000052', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(53, 4, '7', '1', '3', 1, 1, 1, 'profile_only', 'AMP 16HP NTR', '1', 'AUTOMIZER PIPE 16HP NTR', 'آٹومائیزر پائپ NTR 16HP', NULL, '0', 0, '2026-09-29 08:50:15', '2026-09-30 02:03:33', NULL, '10000053', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(54, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'AMP 18HP', '1', 'AUTOMIZER PIPE 18HP', 'آٹومائیزر پائپ  چائینہ 18HP', NULL, '0', 0, '2026-09-29 08:51:43', '2026-09-30 02:02:59', NULL, '10000054', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(55, 4, '10', '1', NULL, 23, 1, 1, 'profile_only', 'AMP 16HP CKD', '1', 'AUTOMIZER PIPE 16HP CKD', 'آٹومائیزر پائپ CKD 16HP', NULL, '0', 0, '2026-09-30 05:05:43', '2026-09-30 05:05:43', NULL, '10000055', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(56, 4, '10', '1', NULL, 23, 1, 1, 'profile_only', 'AMP 18HP CKD', '1', 'AUTOMIZER PIPE 18HP CKD', 'آٹومائیزر پائپ CKD 18HP', NULL, '0', 0, '2026-09-30 05:06:44', '2026-09-30 05:06:44', NULL, '10000056', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(57, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'AMP 18HP NTR', '1', 'AUTOMIZER PIPE 18HP NTR', 'آٹومائیزر پائپ NTR 16HP', NULL, '0', 0, '2026-09-30 05:07:35', '2026-09-30 05:07:35', NULL, '10000057', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(58, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMP 20LD', '1', 'AUTOMIZER PIPE 20LD', 'آٹومائیزر پائپ  20LD', NULL, '0', 0, '2026-09-30 05:09:54', '2026-09-30 05:09:54', NULL, '10000058', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(59, 4, '10', '1', NULL, 23, 1, 1, 'profile_only', 'AMP 20LD CKD', '1', 'AUTOMIZER PIPE 20LD CKD', 'آٹومائیزر پائپ  CKD 20LD', NULL, '0', 0, '2026-09-30 05:11:43', '2026-09-30 05:11:43', NULL, '10000059', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(60, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'AMP 20LD NTR', '1', 'AUTOMIZER PIPE 20LD NTR', 'آٹومائیزر پائپ NTR 20LD', NULL, '0', 0, '2026-09-30 05:13:00', '2026-09-30 05:13:00', NULL, '10000060', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(61, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMP 295', '1', 'AUTOMIZER PIPE 295', 'آٹومائیزر پائپ  295', NULL, '0', 0, '2026-09-30 05:13:56', '2026-09-30 05:13:56', NULL, '10000061', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(62, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMP 4HP', '1', 'AUTOMIZER PIPE 4HP', 'آٹومائیزر پائپ  4HP', NULL, '0', 0, '2026-09-30 05:14:50', '2026-09-30 05:14:50', NULL, '10000062', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(63, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMP 6HP', '1', 'AUTOMIZER PIPE 6HP', 'آٹومائیزر پائپ  6HP', NULL, '0', 0, '2026-09-30 05:15:49', '2026-09-30 05:15:49', NULL, '10000063', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(64, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMP K4100', '1', 'AUTOMIZER PIPE K4100', 'آٹومائیزر پائپ  K4100', NULL, '0', 0, '2026-09-30 05:19:23', '2026-09-30 05:19:23', NULL, '10000064', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(65, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'AMP KM186 NTR', '1', 'AUTOMIZER PIPE KM186 NTR', 'آٹومائیزر پائپ  NTR KM186', NULL, '0', 0, '2026-09-30 05:21:54', '2026-09-30 05:21:54', NULL, '10000065', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(66, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMP LR4105', '1', 'AUTOMIZER PIPE LR4105', 'آٹومائیزر پائپ  LR4105', NULL, '0', 0, '2026-09-30 05:23:57', '2026-09-30 05:23:57', NULL, '10000066', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(67, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AM PLUG 18HP', '1', 'AUTOMIZER PLUG 18HP', 'آٹومائیزر پلگ  18HP', NULL, '0', 0, '2026-09-30 05:25:38', '2026-09-30 05:25:38', NULL, '10000067', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(68, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMSL 16HP', '1', 'AUTOMIZER SELAI 16HP', 'آٹومائیزر سلائی 16HP', NULL, '0', 0, '2026-09-30 05:29:48', '2026-09-30 05:29:48', NULL, '10000068', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(69, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMSP ST', '1', 'AUTOMIZER SPRING ST', 'آٹومائیزرسپرنگ ST', NULL, '0', 0, '2026-09-30 05:31:10', '2026-09-30 05:31:10', NULL, '10000069', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(70, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMS 16HP', '1', 'AUTOMIZER STUD 16HP', 'آٹومائیزر اسٹیڈ  16HP', NULL, '0', 0, '2026-09-30 05:33:09', '2026-09-30 05:33:09', NULL, '10000070', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(71, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMS 16HP N', '1', 'AUTOMIZER STUD 16HP W/NUT', 'آٹومائیزر اسٹیڈ بمعہ نٹ 16HP', NULL, '0', 0, '2026-09-30 05:34:53', '2026-09-30 05:34:53', NULL, '10000071', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(72, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMS 18HP', '1', 'AUTOMIZER STUD 18HP', 'آٹومائیزر اسٹیڈ  18HP', NULL, '0', 0, '2026-09-30 05:35:41', '2026-09-30 05:35:41', NULL, '10000072', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(73, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'AMS 4HP', '1', 'AUTOMIZER STUD 4HP', 'آٹومائیزر اسٹیڈ  4HP', NULL, '0', 0, '2026-09-30 05:36:21', '2026-09-30 05:36:21', NULL, '10000073', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(74, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B PLATE 25DT', '1', 'BACK PLATE 25DT', 'بیک پلیٹ 25DT', NULL, '0', 0, '2026-09-30 05:39:58', '2026-09-30 05:39:58', NULL, '10000074', NULL, '0', NULL, '25DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(75, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B PLATE 4HP', '1', 'BACK PLATE 4HP', 'بیک پلیٹ  4HP', NULL, '0', 0, '2026-09-30 05:40:54', '2026-09-30 05:40:54', NULL, '10000075', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(76, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B PLATE 6HP', '1', 'BACK PLATE 6HP', 'بیک پلیٹ R175', NULL, '0', 0, '2026-09-30 05:41:44', '2026-09-30 05:41:44', NULL, '10000076', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(77, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B PLATE 12DT G', '1', 'BACK PLATE 12DT (GAUGE WALI)', 'بیک پلیٹ گیج والی 12DT', NULL, '0', 0, '2026-09-30 05:43:25', '2026-09-30 05:43:25', NULL, '10000077', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(78, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B PLATE KM186', '1', 'BACK PLATE KM186 CKD', 'بیک پلیٹ KM186', NULL, '0', 0, '2026-09-30 05:44:45', '2026-09-30 05:44:45', NULL, '10000078', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(79, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B PLATE LD D', '1', 'BACK PLATE 20LD (DAGGI)', 'بیک پلیٹ دیگی 20LD', NULL, '0', 0, '2026-09-30 05:46:44', '2026-09-30 05:46:44', NULL, '10000079', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(80, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B PLATE LD L', '1', 'BACK PLATE 20LD (LOHA)', 'بیک پلیٹ لوھا 20LD', NULL, '0', 0, '2026-09-30 05:49:56', '2026-09-30 05:49:56', NULL, '10000080', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(81, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B PLATE ST D', '1', 'BACK PLATE 16HP (DAGGI)', 'بیک پلیٹ دیگی 16HP', NULL, '0', 0, '2026-09-30 05:51:08', '2026-09-30 05:51:08', NULL, '10000081', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(82, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B PLATE ST L', '1', 'BACK PLATE 16HP (LOHA)', 'بیک پلیٹ لوھا 16HP', NULL, '0', 0, '2026-09-30 05:52:32', '2026-09-30 05:52:32', NULL, '10000082', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(83, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BANSARI 4HP', '1', 'BANSARI 4HP', 'بانسری 4HP', NULL, '0', 0, '2026-09-30 05:53:45', '2026-09-30 05:53:45', NULL, '10000083', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(84, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BC 4HP', '1', 'BANSARI CHALLA 4HP', 'بانسری چھلا  4HP', NULL, '0', 0, '2026-09-30 05:55:40', '2026-09-30 05:55:40', NULL, '10000084', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(85, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'BEARING 6314 NTR-D', '1', 'BEARING 6314 NTR-D', 'بیرنگ NTR-D 6314', NULL, '0', 0, '2026-09-30 05:57:20', '2026-09-30 05:57:20', NULL, '10000085', NULL, '0', NULL, '6314', '8409-9999', 'Standard', '0', '0', '0', 1),
(86, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'BEARING 6315 NTR-D', '1', 'BEARING 6315 NTR-D', 'بیرنگ NTR-D 6315', NULL, '0', 0, '2026-09-30 05:58:20', '2026-09-30 05:58:20', NULL, '10000086', NULL, '0', NULL, '6315', '8409-9999', 'Standard', '0', '0', '0', 1),
(87, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP 12DT', '1', 'BEARING PLATE 12DT', 'بیرنگ پلیٹ 12DT', NULL, '0', 0, '2026-09-30 06:01:10', '2026-09-30 06:01:10', NULL, '10000087', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(88, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP 20DF', '1', 'BEARING PLATE 20DF', 'بیرنگ پلیٹ  20DF', NULL, '0', 0, '2026-09-30 06:02:01', '2026-09-30 06:02:01', NULL, '10000088', NULL, '0', NULL, '20DF', '8409-9999', 'Standard', '0', '0', '0', 1),
(89, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP 20DT', '1', 'BEARING PLATE 20DT', 'بیرنگ پلیٹ  20DT', NULL, '0', 0, '2026-09-30 06:02:46', '2026-09-30 06:02:46', NULL, '10000089', NULL, '0', NULL, '20DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(90, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP 4HP', '1', 'BEARING PLATE 4HP', 'بیرنگ پلیٹ  4HP', NULL, '0', 0, '2026-09-30 06:03:31', '2026-09-30 06:03:31', NULL, '10000090', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(91, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP 6HP', '1', 'BEARING PLATE 6HP', 'بیرنگ پلیٹ R175', NULL, '0', 0, '2026-09-30 06:04:23', '2026-09-30 06:04:23', NULL, '10000091', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(92, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP 6HP', '1', 'BEARING PLATE 6HP', 'بیرنگ پلیٹ R175', NULL, '0', 0, '2026-09-30 07:02:53', '2026-09-30 07:02:53', NULL, '10000091', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(93, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP KM148', '1', 'BEARING PLATE KM148', 'بیرنگ پلیٹ  KM148', NULL, '0', 0, '2026-09-30 07:04:15', '2026-09-30 07:04:15', NULL, '10000093', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(94, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP KM160', '1', 'BEARING PLATE KM160', 'بیرنگ پلیٹ  KM160', NULL, '0', 0, '2026-09-30 07:05:16', '2026-09-30 07:05:16', NULL, '10000094', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(95, 4, '10', '1', '3', 21, 1, 1, 'profile_only', 'BP KM186 NM', '1', 'BEARING PLATE KM186 NM', 'بیرنگ پلیٹ نیو ماڈل  KM186', NULL, '0', 0, '2026-09-30 07:06:45', '2026-09-30 07:15:25', NULL, '10000095', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(96, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'BP KM186 NTR', '1', 'BEARING PLATE KM186 NTR', 'بیرنگ پلیٹ NTR KM186', NULL, '0', 0, '2026-09-30 07:08:19', '2026-09-30 07:08:19', NULL, '10000096', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(97, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP LD 6314', '1', 'BEARING PLATE LD 6314', 'بیرنگ پلیٹ LD 6314', NULL, '0', 0, '2026-09-30 07:13:24', '2026-09-30 07:13:24', NULL, '10000097', NULL, '0', NULL, '6314', '8409-9999', 'Standard', '0', '0', '0', 1),
(98, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP LD 6315', '1', 'BEARING PLATE LD 6315', 'بیرنگ پلیٹ LD 6315', NULL, '0', 0, '2026-09-30 07:14:37', '2026-09-30 07:14:37', NULL, '10000098', NULL, '0', NULL, '6315', '8409-9999', 'Standard', '0', '0', '0', 1),
(99, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BP SD1125', '1', 'BEARING PLATE SD1125', 'بیرنگ پلیٹ  SD1125', NULL, '0', 0, '2026-09-30 07:16:57', '2026-09-30 07:16:57', NULL, '10000099', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(100, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'MP ST', '1', 'MAIN PLATE ST', 'مین پلیٹ ST', NULL, '0', 0, '2026-09-30 07:18:12', '2026-09-30 07:18:12', NULL, '10000100', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(101, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'MP ST 6314', '1', 'MAIN PLATE ST 6314', 'مین پلیٹ ST 6314', NULL, '0', 0, '2026-09-30 07:20:03', '2026-09-30 07:20:03', NULL, '10000101', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(102, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'MP ST 6315', '1', 'MAIN PLATE ST 6315', 'مین پلیٹ ST 6315', NULL, '0', 0, '2026-09-30 07:21:02', '2026-09-30 07:21:02', NULL, '10000102', NULL, '0', NULL, '6315', '8409-9999', 'Standard', '0', '0', '0', 1),
(103, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BPR 16HP', '1', 'BEARING PLATE RING 16HP', 'بیرنگ پلیٹ رنگ 16HP', NULL, '0', 0, '2026-09-30 07:23:06', '2026-09-30 07:23:06', NULL, '10000103', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(104, 4, '7', '1', '3', 21, 1, 1, 'profile_only', 'BG 1OHP 000', '1', 'BIGEN 10HP 000', 'بگن سیٹ  000 10HP', NULL, '0', 0, '2026-09-30 07:25:20', '2026-09-30 07:32:23', NULL, '10000104', NULL, '0', NULL, 'JC190', '8409-9999', 'Standard', '0', '0', '0', 1),
(105, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 10HP 025', '1', 'BIGEN 10HP 025', 'بگن 025 10HP', NULL, '0', 0, '2026-09-30 07:27:51', '2026-09-30 07:27:51', NULL, '10000105', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(106, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 10HP 050', '1', 'BIGEN 10HP 050', 'بگن 10HP 050', NULL, '0', 0, '2026-09-30 07:29:36', '2026-09-30 07:29:36', NULL, '10000106', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(107, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 10HP 075', '1', 'BIGEN 10HP 075', 'بگن 10HP 075', NULL, '0', 0, '2026-09-30 07:30:38', '2026-09-30 07:30:38', NULL, '10000107', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(108, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 10HP 100', '1', 'BIGEN 10HP 100', 'بگن 10HP 100', NULL, '0', 0, '2026-09-30 07:31:48', '2026-09-30 07:31:48', NULL, '10000108', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(109, 4, '10', '1', NULL, NULL, 1, 1, 'profile_only', 'BG 10HP 125', '1', 'BIGEN 10HP 125', 'بگن 10HP 125', NULL, '0', 0, '2026-09-30 07:32:37', '2026-09-30 07:32:37', NULL, '10000109', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(110, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 10HP 150', '1', 'BIGEN 10HP 150', 'بگن 10HP 150', NULL, '0', 0, '2026-09-30 07:33:28', '2026-09-30 07:33:28', NULL, '10000110', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(111, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 10HP 175', '1', 'BIGEN 10HP 175', 'بگن 10HP 175', NULL, '0', 0, '2026-09-30 07:35:11', '2026-09-30 07:35:11', NULL, '10000111', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(112, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 10HP 200', '1', 'BIGEN 10HP 200', 'بگن 10HP 200', NULL, '0', 0, '2026-09-30 07:36:22', '2026-09-30 07:36:22', NULL, '10000112', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(113, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 000', '1', 'BIGEN 16HP 000', 'بگن 16HP 000', NULL, '0', 0, '2026-09-30 07:37:55', '2026-09-30 07:37:55', NULL, '10000113', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(114, 4, '10', '1', '3', 21, 1, 1, 'profile_only', 'BG 16HP 025', '1', 'BIGEN 16HP 025', 'بگن 16HP 025', NULL, '0', 0, '2026-09-30 07:39:14', '2026-09-30 07:40:44', NULL, '10000114', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(115, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 050', '1', 'BIGEN 16HP 050', 'بگن 16HP 050', NULL, '0', 0, '2026-09-30 07:40:19', '2026-09-30 07:40:19', NULL, '10000115', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(116, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 075', '1', 'BIGEN 16HP 075', 'بگن 16HP 075', NULL, '0', 0, '2026-09-30 07:42:38', '2026-09-30 07:42:38', NULL, '10000116', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(117, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 100', '1', 'BIGEN 16HP 100', 'بگن 16HP 100', NULL, '0', 0, '2026-09-30 07:44:46', '2026-09-30 07:44:46', NULL, '10000117', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(118, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 125', '1', 'BIGEN 16HP 125', 'بگن 16HP 125', NULL, '0', 0, '2026-09-30 07:45:37', '2026-09-30 07:45:37', NULL, '10000118', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(119, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 150', '1', 'BIGEN 16HP 150', 'بگن 16HP 150', NULL, '0', 0, '2026-09-30 07:46:56', '2026-09-30 07:46:56', NULL, '10000119', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(120, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 175', '1', 'BIGEN 16HP 175', 'بگن 16HP 175', NULL, '0', 0, '2026-09-30 07:47:45', '2026-09-30 07:47:45', NULL, '10000120', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(121, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 200', '1', 'BIGEN 16HP 200', 'بگن 16HP 200', NULL, '0', 0, '2026-09-30 07:48:34', '2026-09-30 07:48:34', NULL, '10000121', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(122, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 225', '1', 'BIGEN 16HP 225', 'بگن 16HP 225', NULL, '0', 0, '2026-09-30 07:49:34', '2026-09-30 07:49:34', NULL, '10000122', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(123, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 250', '1', 'BIGEN 16HP 250', 'بگن 16HP 250', NULL, '0', 0, '2026-09-30 08:28:53', '2026-09-30 08:28:53', NULL, '10000123', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(124, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 275', '1', 'BIGEN 16HP 275', 'بگن 16HP 275', NULL, '0', 0, '2026-09-30 08:29:42', '2026-09-30 08:29:42', NULL, '10000124', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(125, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 300', '1', 'BIGEN 16HP 300', 'بگن 16HP 300', NULL, '0', 0, '2026-09-30 08:30:23', '2026-09-30 08:30:23', NULL, '10000125', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(126, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 325', '1', 'BIGEN 16HP 325', 'بگن 16HP 325', NULL, '0', 0, '2026-09-30 08:31:08', '2026-09-30 08:31:08', NULL, '10000126', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(127, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 16HP 350', '1', 'BIGEN 16HP 350', 'بگن 16HP 350', NULL, '0', 0, '2026-09-30 08:31:53', '2026-09-30 08:31:53', NULL, '10000127', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(128, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 000', '1', 'BIGEN 18HP 000', 'بگن  18HP 000', NULL, '0', 0, '2026-10-01 04:43:05', '2026-10-01 04:43:05', NULL, '10000128', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(129, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 025', '1', 'BIGEN 18HP 025', 'بگن  18HP 025', NULL, '0', 0, '2026-10-01 04:44:04', '2026-10-01 04:44:04', NULL, '10000129', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(130, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 050', '1', 'BIGEN 18HP 050', 'بگن  18HP 050', NULL, '0', 0, '2026-10-01 04:44:53', '2026-10-01 04:44:53', NULL, '10000130', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(131, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 075', '1', 'BIGEN 18HP 075', 'بگن  18HP 075', NULL, '0', 0, '2026-10-01 04:45:52', '2026-10-01 04:45:52', NULL, '10000131', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(132, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 100', '1', 'BIGEN 18HP 100', 'بگن  18HP 100', NULL, '0', 0, '2026-10-01 04:46:51', '2026-10-01 04:46:51', NULL, '10000132', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(133, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 125', '1', 'BIGEN 18HP 125', 'بگن  18HP 125', NULL, '0', 0, '2026-10-01 04:47:32', '2026-10-01 04:47:32', NULL, '10000133', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(134, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 150', '1', 'BIGEN 18HP 150', 'بگن  18HP 150', NULL, '0', 0, '2026-10-01 04:48:10', '2026-10-01 04:48:10', NULL, '10000134', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(135, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 175', '1', 'BIGEN 18HP 175', 'بگن  18HP 175', NULL, '0', 0, '2026-10-01 04:49:07', '2026-10-01 04:49:07', NULL, '10000135', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', NULL),
(136, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 200', '1', 'BIGEN 18HP 200', 'بگن  18HP 200', NULL, '0', 0, '2026-10-01 04:49:54', '2026-10-01 04:49:54', NULL, '10000136', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(137, 4, '10', '1', '3', 21, 1, 1, 'profile_only', 'BG 18HP 225', '1', 'BIGEN 18HP 225', 'بگن  18HP 225', NULL, '0', 0, '2026-10-01 04:50:37', '2026-10-01 04:50:58', NULL, '10000137', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(138, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 250', '1', 'BIGEN 18HP 250', 'بگن  18HP 250', NULL, '0', 0, '2026-10-01 04:51:43', '2026-10-01 04:51:43', NULL, '10000138', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(139, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 275', '2', 'BIGEN 18HP 275', 'بگن  18HP 275', NULL, '0', 0, '2026-10-01 04:52:26', '2026-10-01 04:52:26', NULL, '10000139', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(140, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 300', '1', 'BIGEN 18HP 300', 'بگن  18HP 300', NULL, '0', 0, '2026-10-01 04:53:23', '2026-10-01 04:53:23', NULL, '10000140', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(141, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 325', '1', 'BIGEN 18HP 325', 'بگن  18HP 325', NULL, '0', 0, '2026-10-01 04:54:13', '2026-10-01 04:54:13', NULL, '10000141', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(142, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 18HP 350', '1', 'BIGEN 18HP 350', 'بگن  18HP 350', NULL, '0', 0, '2026-10-01 04:55:05', '2026-10-01 04:55:05', NULL, '10000142', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(143, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 000', '1', 'BIGEN 25HP 000', 'بگن  25HP 000', NULL, '0', 0, '2026-10-01 04:57:09', '2026-10-01 04:57:09', NULL, '10000143', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(144, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 025', '1', 'BIGEN 25HP 025', 'بگن  25HP 025', NULL, '0', 0, '2026-10-01 04:57:54', '2026-10-01 04:57:54', NULL, '10000144', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(145, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 050', '1', 'BIGEN 25HP 050', 'بگن  25HP 050', NULL, '0', 0, '2026-10-01 04:58:39', '2026-10-01 04:58:39', NULL, '10000145', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(146, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 075', '1', 'BIGEN 25HP 075', 'بگن  25HP  075', NULL, '0', 0, '2026-10-01 04:59:45', '2026-10-01 04:59:45', NULL, '10000146', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(147, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 100', '1', 'BIGEN 25HP 100', 'بگن  25HP  100', NULL, '0', 0, '2026-10-01 05:00:53', '2026-10-01 05:00:53', NULL, '10000147', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(148, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 125', '1', 'BIGEN 25HP 125', 'بگن  25HP  125', NULL, '0', 0, '2026-10-01 05:01:41', '2026-10-01 05:01:41', NULL, '10000148', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(149, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 150', '1', 'BIGEN 25HP 150', 'بگن  25HP  150', NULL, '0', 0, '2026-10-01 05:02:21', '2026-10-01 05:02:21', NULL, '10000149', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(150, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 175', '1', 'BIGEN 25HP 175', 'بگن  25HP  175', NULL, '0', 0, '2026-10-01 05:03:22', '2026-10-01 05:03:22', NULL, '10000150', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(151, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 200', '1', 'BIGEN 25HP 200', 'بگن  25HP  200', NULL, '0', 0, '2026-10-01 05:04:36', '2026-10-01 05:04:36', NULL, '10000151', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(152, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 225', '1', 'BIGEN 25HP 225', 'بگن  25HP  225', NULL, '0', 0, '2026-10-01 05:05:17', '2026-10-01 05:05:17', NULL, '10000152', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(153, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 250', '1', 'BIGEN 25HP 250', 'بگن  25HP  250', NULL, '0', 0, '2026-10-01 05:05:58', '2026-10-01 05:05:58', NULL, '10000153', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(154, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 275', '1', 'BIGEN 25HP 275', 'بگن  25HP  275', NULL, '0', 0, '2026-10-01 05:06:44', '2026-10-01 05:06:44', NULL, '10000154', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(155, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 300', '1', 'BIGEN 25HP 300', 'بگن  25HP  300', NULL, '0', 0, '2026-10-01 05:07:27', '2026-10-01 05:07:27', NULL, '10000155', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(156, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 325', '1', 'BIGEN 25HP 325', 'بگن  25HP  325', NULL, '0', 0, '2026-10-01 05:08:20', '2026-10-01 05:08:20', NULL, '10000156', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(157, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 25HP 350', '1', 'BIGEN 25HP 350', 'بگن  25HP  350', NULL, '0', 0, '2026-10-01 05:09:07', '2026-10-01 05:09:07', NULL, '10000157', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(158, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 4HP 000', '1', 'BIGEN 4HP 000', 'بگن  4HP  000', NULL, '0', 0, '2026-10-01 05:10:09', '2026-10-01 05:10:09', NULL, '10000158', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(159, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 4HP 025', '1', 'BIGEN 4HP 025', 'بگن  4HP  025', NULL, '0', 0, '2026-10-01 05:11:49', '2026-10-01 05:11:49', NULL, '10000159', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(160, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 4HP 050', '1', 'BIGEN 4HP 050', 'بگن  4HP  050', NULL, '0', 0, '2026-10-01 05:12:26', '2026-10-01 05:12:26', NULL, '10000160', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(161, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 4HP 075', '1', 'BIGEN 4HP 075', 'بگن  4HP  075', NULL, '0', 0, '2026-10-01 05:13:07', '2026-10-01 05:13:07', NULL, '10000161', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(162, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 4HP 100', '1', 'BIGEN 4HP 100', 'بگن  4HP  100', NULL, '0', 0, '2026-10-01 05:13:47', '2026-10-01 05:13:47', NULL, '10000162', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(163, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 4HP 125', '1', 'BIGEN 4HP 125', 'بگن  4HP  125', NULL, '0', 0, '2026-10-01 05:14:23', '2026-10-01 05:14:23', NULL, '10000163', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(164, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 4HP 150', '1', 'BIGEN 4HP 150', 'بگن  4HP  150', NULL, '0', 0, '2026-10-01 05:14:58', '2026-10-01 05:14:58', NULL, '10000164', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(165, 4, '10', '1', '3', 21, 1, 1, 'profile_only', 'BG 4HP 175', '1', 'BIGEN 4HP 175', 'بگن  4HP 175', NULL, '0', 0, '2026-10-01 05:15:40', '2026-10-01 05:16:21', NULL, '10000165', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(166, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 4HP 200', '1', 'BIGEN 4HP 200', 'بگن  4HP  200', NULL, '0', 0, '2026-10-01 05:17:26', '2026-10-01 05:17:26', NULL, '10000166', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(167, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 000', '1', 'BIGEN 6HP 000', 'بگن  R175  000', NULL, '0', 0, '2026-10-01 05:19:20', '2026-10-01 05:19:20', NULL, '10000167', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(168, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 025', '1', 'BIGEN 6HP 025', 'بگن  R175  025', NULL, '0', 0, '2026-10-01 05:20:01', '2026-10-01 05:20:01', NULL, '10000168', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(169, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 050', '1', 'BIGEN 6HP 050', 'بگن  R175  050', NULL, '0', 0, '2026-10-01 05:20:37', '2026-10-01 05:20:37', NULL, '10000169', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(170, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 075', '1', 'BIGEN 6HP 075', 'بگن  R175  075', NULL, '0', 0, '2026-10-01 05:21:24', '2026-10-01 05:21:24', NULL, '10000170', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(171, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 100', '1', 'BIGEN 6HP 100', 'بگن  R175  100', NULL, '0', 0, '2026-10-01 05:22:42', '2026-10-01 05:22:42', NULL, '10000171', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(172, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 125', '2', 'BIGEN 6HP 125', 'بگن  R175  125', NULL, '0', 0, '2026-10-01 05:23:19', '2026-10-01 05:23:19', NULL, '10000172', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(173, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 150', '1', 'BIGEN 6HP 150', 'بگن  R175  150', NULL, '0', 0, '2026-10-01 05:23:58', '2026-10-01 05:23:58', NULL, '10000173', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(174, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 175', '1', 'BIGEN 6HP 175', 'بگن  R175  175', NULL, '0', 0, '2026-10-01 05:24:39', '2026-10-01 05:24:39', NULL, '10000174', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(175, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 200', '1', 'BIGEN 6HP 200', 'بگن  R175  200', NULL, '0', 0, '2026-10-01 05:25:20', '2026-10-01 05:25:20', NULL, '10000175', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(176, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 225', '1', 'BIGEN 6HP 225', 'بگن  R175  225', NULL, '0', 0, '2026-10-01 05:26:08', '2026-10-01 05:26:08', NULL, '10000176', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(177, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 6HP 250', '1', 'BIGEN 6HP 250', 'بگن  R175  250', NULL, '0', 0, '2026-10-01 05:26:49', '2026-10-01 05:26:49', NULL, '10000177', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(178, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 24HP 000', '1', 'BIGEN 24HP 000', 'بگن  24HP  000', NULL, '0', 0, '2026-10-01 05:29:51', '2026-10-01 05:29:51', NULL, '10000178', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(179, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 24HP 025', '1', 'BIGEN 24HP 025', 'بگن  24HP 025', NULL, '0', 0, '2026-10-01 05:30:29', '2026-10-01 05:30:29', NULL, '10000179', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(180, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 24HP 050', '1', 'BIGEN 24HP 050', 'بگن  24HP  050', NULL, '0', 0, '2026-10-01 05:31:01', '2026-10-01 05:31:01', NULL, '10000180', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(181, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 24HP 075', '1', 'BIGEN 24HP 075', 'بگن  24HP 075', NULL, '0', 0, '2026-10-01 05:31:49', '2026-10-01 05:31:49', NULL, '10000181', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(182, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 24HP 100', '1', 'BIGEN 24HP 100', 'بگن  24HP  100', NULL, '0', 0, '2026-10-01 05:32:26', '2026-10-01 05:32:26', NULL, '10000182', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(183, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 24HP 125', '1', 'BIGEN 24HP 125', 'بگن  24HP  125', NULL, '0', 0, '2026-10-01 05:33:02', '2026-10-01 05:33:02', NULL, '10000183', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(184, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 24HP 150', '1', 'BIGEN 24HP 150', 'بگن  24HP  150', NULL, '0', 0, '2026-10-01 05:33:38', '2026-10-01 05:33:38', NULL, '10000184', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(185, 4, '10', '1', '3', 21, 1, 1, 'profile_only', 'BG 5HP 000', '1', 'BIGEN R175-II 000', 'بگن  R175-II  000', NULL, '0', 0, '2026-10-01 05:35:06', '2026-10-01 05:36:25', NULL, '10000185', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(186, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 5HP 025', '1', 'BIGEN 175-II 025', 'بگن  R175-II  025', NULL, '0', 0, '2026-10-01 05:35:58', '2026-10-01 05:35:58', NULL, '10000186', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(187, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 5HP 050', '1', 'BIGEN R175-II 050', 'بگن  R175-II  050', NULL, '0', 0, '2026-10-01 05:37:03', '2026-10-01 05:37:03', NULL, '10000187', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(188, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 5HP 075', '1', 'BIGEN R175-II 075', 'بگن  R175-II  075', NULL, '0', 0, '2026-10-01 05:38:18', '2026-10-01 05:38:18', NULL, '10000188', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(189, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 5HP 100', '1', 'BIGEN R175-II 100', 'بگن  R175-II  100', NULL, '0', 0, '2026-10-01 05:39:16', '2026-10-01 05:39:16', NULL, '10000189', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(190, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 5HP 125', '1', 'BIGEN R175-II 125', 'بگن  R175-II  125', NULL, '0', 0, '2026-10-01 05:40:09', '2026-10-01 05:40:09', NULL, '10000190', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(191, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 5HP 150', '1', 'BIGEN R175-II 150', 'بگن  R175-II  150', NULL, '0', 0, '2026-10-01 05:40:49', '2026-10-01 05:40:49', NULL, '10000191', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(192, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM130 000', '1', 'BIGEN KM130 000', 'بگن  KM130  000', NULL, '0', 0, '2026-10-01 05:42:10', '2026-10-01 05:42:10', NULL, '10000192', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1);
INSERT INTO `products` (`id`, `branch_id`, `creater_id`, `category_id`, `sub_category_id`, `brand_id`, `is_part`, `is_assembled`, `completion_status`, `item_code`, `unit_id`, `item_name`, `item_name_urdu`, `color`, `price`, `alert_quantity`, `created_at`, `updated_at`, `deleted_at`, `barcode_path`, `initial_stock`, `wholesale_price`, `image`, `model`, `hs_code`, `pack_type`, `pack_qty`, `piece_per_pack`, `loose_piece`, `type_id`) VALUES
(193, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM130 025', '1', 'BIGEN KM130 025', 'بگن  KM130  025', NULL, '0', 0, '2026-10-01 05:42:48', '2026-10-01 05:42:48', NULL, '10000193', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(194, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM130 050', '1', 'BIGEN KM130 050', 'بگن  KM130  050', NULL, '0', 0, '2026-10-01 05:44:20', '2026-10-01 05:44:20', NULL, '10000194', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(195, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM130 075', '1', 'BIGEN KM130 075', 'بگن  KM130  075', NULL, '0', 0, '2026-10-01 05:45:00', '2026-10-01 05:45:00', NULL, '10000195', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(196, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM130 100', '1', 'BIGEN KM130 100', 'بگن  KM130  100', NULL, '0', 0, '2026-10-01 05:46:06', '2026-10-01 05:46:06', NULL, '10000196', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(197, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 000', '1', 'BIGEN KM160 000', 'بگن  KM160  000', NULL, '0', 0, '2026-10-01 05:46:55', '2026-10-01 05:46:55', NULL, '10000197', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(198, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 025', '1', 'BIGEN KM160 025', 'بگن  KM160  025', NULL, '0', 0, '2026-10-01 05:47:38', '2026-10-01 05:47:38', NULL, '10000198', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(199, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 050', '1', 'BIGEN KM160 050', 'بگن  KM160  050', NULL, '0', 0, '2026-10-01 05:48:12', '2026-10-01 05:48:12', NULL, '10000199', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(200, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 075', '1', 'BIGEN KM160 075', 'بگن  KM160  075', NULL, '0', 0, '2026-10-01 05:48:51', '2026-10-01 05:48:51', NULL, '10000200', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(201, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 100', '1', 'BIGEN KM160 100', 'بگن  KM160  100', NULL, '0', 0, '2026-10-01 05:49:45', '2026-10-01 05:49:45', NULL, '10000201', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(202, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 125', '1', 'BIGEN KM160 125', 'بگن  KM160  125', NULL, '0', 0, '2026-10-01 05:50:40', '2026-10-01 05:50:40', NULL, '10000202', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(203, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 150', '1', 'BIGEN KM160 150', 'بگن  KM160  150', NULL, '0', 0, '2026-10-01 05:51:19', '2026-10-01 05:51:19', NULL, '10000203', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(204, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 175', '2', 'BIGEN KM160 175', 'بگن  KM160  175', NULL, '0', 0, '2026-10-01 05:51:57', '2026-10-01 05:51:57', NULL, '10000204', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(205, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 200', '1', 'BIGEN KM160 200', 'بگن  KM160  200', NULL, '0', 0, '2026-10-01 05:53:08', '2026-10-01 05:53:08', NULL, '10000205', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(206, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 225', '1', 'BIGEN KM160 225', 'بگن  KM160 225', NULL, '0', 0, '2026-10-01 05:53:50', '2026-10-01 05:53:50', NULL, '10000206', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', NULL),
(207, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM160 250', '1', 'BIGEN KM160 250', 'بگن  KM160  250', NULL, '0', 0, '2026-10-01 05:54:38', '2026-10-01 05:54:38', NULL, '10000207', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(208, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM186 000', '1', 'BIGEN KM186 000', 'بگن  KM186  000', NULL, '0', 0, '2026-10-01 05:55:42', '2026-10-01 05:55:42', NULL, '10000208', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(209, 4, '10', '1', '3', 21, 1, 1, 'profile_only', 'BG KM186 025', '1', 'BIGEN KM186 025', 'بگن  KM186  025', NULL, '0', 0, '2026-10-01 05:56:18', '2026-10-01 05:58:27', NULL, '10000209', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(210, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM186 050', '1', 'BIGEN KM186 050', 'بگن  KM186  050', NULL, '0', 0, '2026-10-01 05:57:40', '2026-10-01 05:57:40', NULL, '10000210', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(211, 4, '10', '1', '3', 21, 1, 1, 'profile_only', 'BG KM1856 075', '1', 'BIGEN KM186 075', 'بگن  KM186  075', NULL, '0', 0, '2026-10-01 05:59:27', '2026-10-01 05:59:54', NULL, '10000211', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(212, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM186 100', '1', 'BIGEN KM186 100', 'بگن  KM186  100', NULL, '0', 0, '2026-10-01 06:00:34', '2026-10-01 06:00:34', NULL, '10000212', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(213, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM186 125', '1', 'BIGEN KM186 125', 'بگن  KM186  125', NULL, '0', 0, '2026-10-01 06:01:21', '2026-10-01 06:01:21', NULL, '10000213', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(214, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM186 150', '1', 'BIGEN KM186 150', 'بگن  KM186  150', NULL, '0', 0, '2026-10-01 06:01:58', '2026-10-01 06:01:58', NULL, '10000214', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(215, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM186 175', '1', 'BIGEN KM186 175', 'بگن  KM186  175', NULL, '0', 0, '2026-10-01 06:02:37', '2026-10-01 06:02:37', NULL, '10000215', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(216, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM186 200', '1', 'BIGEN KM186 200', 'بگن  KM186  200', NULL, '0', 0, '2026-10-01 06:03:12', '2026-10-01 06:03:12', NULL, '10000216', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(217, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG KM186 225', '1', 'BIGEN KM1856 225', 'بگن  KM186  225', NULL, '0', 0, '2026-10-01 06:03:48', '2026-10-01 06:03:48', NULL, '10000217', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(218, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG LR4105 000', '1', 'BIGEN LR4105 000', 'بگن   LR4105 000', NULL, '0', 0, '2026-10-01 06:05:29', '2026-10-01 06:05:29', NULL, '10000218', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(219, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG LR4105 025', '1', 'BIGEN LR4105 025', 'بگن   LR4105 025', NULL, '0', 0, '2026-10-01 06:06:09', '2026-10-01 06:06:09', NULL, '10000219', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(220, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG LR4105 050', '1', 'BIGEN LR4105 050', 'بگن   LR4105 050', NULL, '0', 0, '2026-10-01 06:06:48', '2026-10-01 06:06:48', NULL, '10000220', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(221, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 000', '1', 'BIGEN SD1120 000', 'بگن   SD1120  000', NULL, '0', 0, '2026-10-01 07:10:37', '2026-10-01 07:10:37', NULL, '10000221', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(222, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 025', '1', 'BIGEN SD1120 025', 'بگن   SD1120  025', NULL, '0', 0, '2026-10-01 07:11:14', '2026-10-01 07:11:14', NULL, '10000222', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(223, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 050', '1', 'BIGEN SD1120 050', 'بگن   SD1120  050', NULL, '0', 0, '2026-10-01 07:11:54', '2026-10-01 07:11:54', NULL, '10000223', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(224, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 075', '1', 'BIGEN SD1120 075', 'بگن   SD1120  075', NULL, '0', 0, '2026-10-01 07:12:31', '2026-10-01 07:12:31', NULL, '10000224', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(225, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 100', '1', 'BIGEN SD1120 100', 'بگن   SD1120  100', NULL, '0', 0, '2026-10-01 07:13:10', '2026-10-01 07:13:10', NULL, '10000225', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(226, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 125', '1', 'BIGEN SD1120 125', 'بگن   SD1120 125', NULL, '0', 0, '2026-10-01 07:13:46', '2026-10-01 07:13:46', NULL, '10000226', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(227, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 150', '1', 'BIGEN SD1120 150', 'بگن   SD1120  150', NULL, '0', 0, '2026-10-01 07:14:27', '2026-10-01 07:14:27', NULL, '10000227', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(228, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 175', '1', 'BIGEN SD1120 175', 'بگن   SD1120  175', NULL, '0', 0, '2026-10-01 07:15:04', '2026-10-01 07:15:04', NULL, '10000228', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(229, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 200', '1', 'BIGEN SD1120 200', 'بگن   SD1120  200', NULL, '0', 0, '2026-10-01 07:15:43', '2026-10-01 07:15:43', NULL, '10000229', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(230, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 225', '1', 'BIGEN SD1120 225', 'بگن   SD1120  225', NULL, '0', 0, '2026-10-01 07:16:28', '2026-10-01 07:16:28', NULL, '10000230', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(231, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 250', '1', 'BIGEN SD1120 250', 'بگن   SD1120  250', NULL, '0', 0, '2026-10-01 07:17:02', '2026-10-01 07:17:02', NULL, '10000231', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(232, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 275', '1', 'BIGEN SD1120 275', 'بگن   SD1120  275', NULL, '0', 0, '2026-10-01 07:17:40', '2026-10-01 07:17:40', NULL, '10000232', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(233, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1120 300', '1', 'BIGEN SD1120 300', 'بگن   SD1120  300', NULL, '0', 0, '2026-10-01 07:18:13', '2026-10-01 07:18:13', NULL, '10000233', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(234, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 000', '1', 'BIGEN SD1125 000', 'بگن   SD1125  000', NULL, '0', 0, '2026-10-01 07:19:32', '2026-10-01 07:19:32', NULL, '10000234', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(235, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 025', '1', 'BIGEN SD1125 025', 'بگن   SD1125  025', NULL, '0', 0, '2026-10-01 07:20:10', '2026-10-01 07:20:10', NULL, '10000235', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(236, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 050', '1', 'BIGEN SD1125 050', 'بگن   SD1125  050', NULL, '0', 0, '2026-10-01 07:20:43', '2026-10-01 07:20:43', NULL, '10000236', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(237, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 075', '1', 'BIGEN SD1125 075', 'بگن   SD1125  075', NULL, '0', 0, '2026-10-01 07:21:22', '2026-10-01 07:21:22', NULL, '10000237', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(238, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 100', '1', 'BIGEN SD1125 100', 'بگن   SD1125  100', NULL, '0', 0, '2026-10-01 07:21:57', '2026-10-01 07:21:57', NULL, '10000238', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(239, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 125', '1', 'BIGEN SD1125 125', 'بگن   SD1125  125', NULL, '0', 0, '2026-10-01 07:22:33', '2026-10-01 07:22:33', NULL, '10000239', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(240, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 150', '2', 'BIGEN SD1125 150', 'بگن   SD1125  150', NULL, '0', 0, '2026-10-01 07:23:06', '2026-10-01 07:23:06', NULL, '10000240', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(241, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 175', '1', 'BIGEN SD1125 175', 'بگن   SD1125  175', NULL, '0', 0, '2026-10-01 07:23:41', '2026-10-01 07:23:41', NULL, '10000241', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(242, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 200', '1', 'BIGEN SD1125 200', 'بگن   SD1125  200', NULL, '0', 0, '2026-10-01 07:24:18', '2026-10-01 07:24:18', NULL, '10000242', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(243, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 225', '1', 'BIGEN SD1125 225', 'بگن   SD1125  225', NULL, '0', 0, '2026-10-01 07:24:54', '2026-10-01 07:24:54', NULL, '10000243', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(244, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 250', '1', 'BIGEN SD1125 250', 'بگن   SD1125 250', NULL, '0', 0, '2026-10-01 07:25:29', '2026-10-01 07:25:29', NULL, '10000244', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(245, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 275', '1', 'BIGEN SD1125 275', 'بگن   SD1125  275', NULL, '0', 0, '2026-10-01 07:26:09', '2026-10-01 07:26:09', NULL, '10000245', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(246, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 300', '1', 'BIGEN SD1125 300', 'بگن   SD1125  300', NULL, '0', 0, '2026-10-01 07:26:43', '2026-10-01 07:26:43', NULL, '10000246', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(247, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 325', '1', 'BIGEN SD1125 325', 'بگن   SD1125  325', NULL, '0', 0, '2026-10-01 07:27:16', '2026-10-01 07:27:16', NULL, '10000247', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(248, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG SD1125 350', '1', 'BIGEN SD1125 350', 'بگن   SD1125  350', NULL, '0', 0, '2026-10-01 07:27:52', '2026-10-01 07:27:52', NULL, '10000248', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(249, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG ZH1125 000', '1', 'BIGEN ZH1125 000', 'بگن   ZH1125  000', NULL, '0', 0, '2026-10-01 07:28:45', '2026-10-01 07:28:45', NULL, '10000249', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(250, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG ZH1125 025', '1', 'BIGEN ZH1125 025', 'بگن   ZH1125  025', NULL, '0', 0, '2026-10-01 07:29:29', '2026-10-01 07:29:29', NULL, '10000250', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(251, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG ZH1125 050', '1', 'BIGEN ZH1125 050', 'بگن   ZH1125  050', NULL, '0', 0, '2026-10-01 07:30:07', '2026-10-01 07:30:07', NULL, '10000251', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(252, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG ZH1125 075', '1', 'BIGEN ZH1125 075', 'بگن   ZH1125  075', NULL, '0', 0, '2026-10-01 07:30:43', '2026-10-01 07:30:43', NULL, '10000252', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(253, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG ZH1125 100', '1', 'BIGEN ZH1125 100', 'بگن   ZH1125  100', NULL, '0', 0, '2026-10-01 07:31:15', '2026-10-01 07:31:15', NULL, '10000253', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(254, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG ZH1125 125', '1', 'BIGEN ZH1125 125', 'بگن   ZH1125  125', NULL, '0', 0, '2026-10-01 07:32:00', '2026-10-01 07:32:00', NULL, '10000254', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(255, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG ZH1125 150', '1', 'BIGEN ZH1125 150', 'بگن   ZH1125  150', NULL, '0', 0, '2026-10-01 07:32:34', '2026-10-01 07:32:34', NULL, '10000255', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(256, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG ZH1125 175', '1', 'BIGEN ZH1125 175', 'بگن   ZH1125  175', NULL, '0', 0, '2026-10-01 07:33:19', '2026-10-01 07:33:19', NULL, '10000256', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(257, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG ZH1125 200', '1', 'BIGEN ZH1125 200', 'بگن   ZH1125  200', NULL, '0', 0, '2026-10-01 07:34:02', '2026-10-01 07:34:02', NULL, '10000257', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(258, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG YD4102', '1', 'BIGEN YD4102', 'بگن   YD4102  000', NULL, '0', 0, '2026-10-01 07:35:11', '2026-10-01 07:35:11', NULL, '10000258', NULL, '0', NULL, 'YD4102', '8409-9999', 'Standard', '0', '0', '0', 1),
(259, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG LR6105 000', '1', 'BIGEN LR6105 000', 'بگن   LR6105  000', NULL, '0', 0, '2026-10-01 07:35:55', '2026-10-01 07:35:55', NULL, '10000259', NULL, '0', NULL, 'LR6105', '8409-9999', 'Standard', '0', '0', '0', 1),
(260, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 2105 000 S', '1', 'BIGEN 2105 000 (SELF)', 'بگن سلف   2105  000', NULL, '0', 0, '2026-10-01 07:37:50', '2026-10-01 07:37:50', NULL, '10000260', NULL, '0', NULL, '2105', '8409-9999', 'Standard', '0', '0', '0', 1),
(261, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 2105 025 S', '2', 'BIGEN 2105 025 (SELF)', 'بگن سلف   2105  025', NULL, '0', 0, '2026-10-01 07:38:44', '2026-10-01 07:38:44', NULL, '10000261', NULL, '0', NULL, '2105', '8409-9999', 'Standard', '0', '0', '0', 1),
(262, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BG 2105 050 S', '1', 'BIGEN 2105 050 (SELF)', 'بگن سلف   2105  050', NULL, '0', 0, '2026-10-01 07:39:27', '2026-10-01 07:39:27', NULL, '10000262', NULL, '0', NULL, '2105', '8409-9999', 'Standard', '0', '0', '0', 1),
(263, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 10HP', '1', 'BLOCK 10HP', 'بلاک  10HP', NULL, '0', 0, '2026-10-01 07:41:49', '2026-10-01 07:41:49', NULL, '10000263', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(264, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 16HP B', '1', 'BLOCK 16HP (BEARING WALA)', 'بلاک بیرنگ والا  16HP', NULL, '0', 0, '2026-10-01 07:43:10', '2026-10-01 07:43:10', NULL, '10000264', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(265, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 20HP B', '1', 'BLOCK 20HP (BEARING WALA)', 'بلاک بیرنگ والا  20HP', NULL, '0', 0, '2026-10-01 07:44:12', '2026-10-01 07:44:12', NULL, '10000265', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(266, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 20HP BS', '1', 'BLOCK 20HP (BUSH WALA)', 'بلاک بش والا  20HP', NULL, '0', 0, '2026-10-01 08:20:36', '2026-10-01 08:20:36', NULL, '10000266', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(267, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 25HP', '1', 'BLOCK 25HP (BEARING WALA)', 'بلاک بیرنگ والا  25HP', NULL, '0', 0, '2026-10-01 08:21:58', '2026-10-01 08:21:58', NULL, '10000267', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(268, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 25LD', '1', 'BLOCK 25LD', 'بلاک   25LD', NULL, '0', 0, '2026-10-01 08:22:39', '2026-10-01 08:22:39', NULL, '10000268', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(269, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 20LD', '1', 'BLOCK 20LD', 'بلاک  20LD', NULL, '0', 0, '2026-10-01 08:23:27', '2026-10-01 08:23:27', NULL, '10000269', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(270, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 295 24H', '1', 'BLOCK 295 24 HOLES', 'بلاک 24 سوراخ  295', NULL, '0', 0, '2026-10-01 08:25:30', '2026-10-01 08:25:30', NULL, '10000270', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(271, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 6HP', '1', 'BLOCK 6HP', 'بلاک  R175', NULL, '0', 0, '2026-10-01 08:26:32', '2026-10-01 08:26:32', NULL, '10000271', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(272, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 8HP', '1', 'BLOCK 8HP', 'بلاک  R180', NULL, '0', 0, '2026-10-01 08:27:09', '2026-10-01 08:27:09', NULL, '10000272', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(273, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B K4100', '1', 'BLOCK K4100', 'بلاک  K4100', NULL, '0', 0, '2026-10-01 08:28:12', '2026-10-01 08:28:12', NULL, '10000273', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(274, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B KM130', '1', 'BLOCK KM130', 'بلاک  KM130', NULL, '0', 0, '2026-10-01 08:29:53', '2026-10-01 08:29:53', NULL, '10000274', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(275, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B KM138', '1', 'BLOCK KM138', 'بلاک  KM138', NULL, '0', 0, '2026-10-01 08:30:33', '2026-10-01 08:30:33', NULL, '10000275', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(276, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B K148', '1', 'BLOCK KM148', 'بلاک  KM148', NULL, '0', 0, '2026-10-01 08:31:18', '2026-10-01 08:31:18', NULL, '10000276', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(277, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B KM186', '1', 'BLOCK KM186', 'بلاک  KM186', NULL, '0', 0, '2026-10-01 08:32:07', '2026-10-01 08:32:07', NULL, '10000277', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(278, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B LR4105', '1', 'BLOCK LR4105', 'بلاک  LR4105', NULL, '0', 0, '2026-10-01 08:32:43', '2026-10-01 08:32:43', NULL, '10000278', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(279, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B LR6105', '1', 'BLOCK LR6105', 'بلاک  LR6105', NULL, '0', 0, '2026-10-01 08:33:23', '2026-10-01 08:33:23', NULL, '10000279', NULL, '0', NULL, 'LR6105', '8409-9999', 'Standard', '0', '0', '0', 1),
(280, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'B 295 23 H', '1', 'BLOCK 295 23 (HOLES)', 'بلاک 23 سوراخ  295', NULL, '0', 0, '2026-10-01 08:34:56', '2026-10-01 08:34:56', NULL, '10000280', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(281, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BLOCK BUSH 25HP', '1', 'BLOCK BUSH 25HP', 'بلاک بش  25HP', NULL, '0', 0, '2026-10-01 08:36:25', '2026-10-01 08:36:25', NULL, '10000281', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(282, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BD DT', '1', 'BLOUR DABBI DT', 'بلور ڈبی DT', NULL, '0', 0, '2026-10-01 08:37:27', '2026-10-01 08:37:27', NULL, '10000282', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(283, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BD LD', '1', 'BLOUR DABBI LD', 'بلور ڈبی  LD', NULL, '0', 0, '2026-10-01 08:38:12', '2026-10-01 08:38:12', NULL, '10000283', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(284, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'BD LD NTR', '1', 'BLOUR DABBI LD NTR', 'بلور ڈبی NTR  LD', NULL, '0', 0, '2026-10-01 08:39:22', '2026-10-01 08:39:22', NULL, '10000284', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(285, 4, '9', '1', '3', 21, 1, 1, 'profile_only', 'B DHAKAN K4100', '1', 'BLOUR DHAKAN K4100 COMPLETE PLASTIC', 'بلورڈھکن K4100 مکمل پلاسٹک', NULL, '0', 0, '2026-10-01 09:59:43', '2026-10-01 09:59:43', NULL, '10000285', NULL, '0', NULL, 'K4100', '8409', 'Standard', '0', '0', '0', 1),
(286, 4, '9', '1', '3', 21, 1, 1, 'profile_only', 'B DHKAN 295', '1', 'BLOUR DHAKAN 295', 'بلور ڈھکن 295', NULL, '0', 0, '2026-10-01 10:01:24', '2026-10-01 10:01:24', NULL, '10000286', NULL, '0', NULL, '295', '8409', 'Standard', '0', '0', '0', 1),
(287, 4, '9', '1', '3', 21, 1, 1, 'profile_only', 'B PLATE K4100', '1', 'BLOUR PLATE K4100', 'بلور پلیٹ  K4100', NULL, '0', 0, '2026-10-01 10:03:30', '2026-10-01 10:03:30', NULL, '10000287', NULL, '0', NULL, 'K4100', '8409', 'Standard', '0', '0', '0', 1),
(288, 4, '9', '1', '3', 21, 1, 1, 'profile_only', 'BB ST', '1', 'BODY BUSH ST', 'باڈی بش ST', NULL, '0', 0, '2026-10-01 10:05:16', '2026-10-01 10:05:16', NULL, '10000288', NULL, '0', NULL, 'ST', '8409', 'Standard', '0', '0', '0', 1),
(289, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BS 25LD', '1', 'BUSH SET 25LD', 'بش سیٹ  25LD', NULL, '0', 0, '2026-10-03 05:33:23', '2026-10-03 05:33:23', NULL, '10000289', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(290, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BS DT', '1', 'BUSH SET DT', 'بش سیٹ  DT', NULL, '0', 0, '2026-10-03 05:34:01', '2026-10-03 05:34:01', NULL, '10000290', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(291, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'BS ST', '1', 'BUSH SET ST', 'بش سیٹ  ST', NULL, '0', 0, '2026-10-03 05:34:35', '2026-10-03 05:34:35', NULL, '10000291', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(292, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CB 16HP', '1', 'CAM BUSH 16HP', 'کیم بش  16HP', NULL, '0', 0, '2026-10-03 05:35:55', '2026-10-03 05:35:55', NULL, '10000292', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(293, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CB DT', '1', 'CAM BUSH DT', 'کیم بش  16DT', NULL, '0', 0, '2026-10-03 05:36:58', '2026-10-03 05:36:58', NULL, '10000293', NULL, '0', NULL, '16DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(294, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CB K4100', '1', 'CAM BUSH K4100', 'کیم بش  K4100', NULL, '0', 0, '2026-10-03 05:37:48', '2026-10-03 05:37:48', NULL, '10000294', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(295, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CB KM186', '1', 'CAM BUSH KM186', 'کیم بش  KM186', NULL, '0', 0, '2026-10-03 05:38:36', '2026-10-03 05:38:36', NULL, '10000295', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(296, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CB LD B', '1', 'CAM BUSH LD (BIG)', 'کیم بش ‏‏بڑا  LD', NULL, '0', 0, '2026-10-03 05:42:48', '2026-10-03 05:42:48', NULL, '10000296', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(297, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CB LD S', '1', 'CAM BUSH LD (SMALL)', 'کیم بش چھوٹا  LD', NULL, '0', 0, '2026-10-03 05:44:34', '2026-10-03 05:44:34', NULL, '10000297', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(298, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CB LR4105', '1', 'CAM BUSH LR4105', 'کیم بش  LR4105', NULL, '0', 0, '2026-10-03 05:45:24', '2026-10-03 05:45:24', NULL, '10000298', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(299, 4, '10', '1', '3', 21, 1, 1, 'profile_only', 'C CATER ST', '1', 'CRANK CARTER ST', 'کرینک کارٹر  ST', NULL, '0', 0, '2026-10-03 05:46:43', '2026-10-03 07:00:51', NULL, '10000299', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(300, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C CATER LD', '1', 'CAM CATER LD', 'کیم کارٹر  LD', NULL, '0', 0, '2026-10-03 05:50:54', '2026-10-03 05:50:54', NULL, '10000300', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(301, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'Cam G KM138 FT', '1', 'CAM GEAR KM138 FT', 'کیم گراری  FT KM138', NULL, '0', 0, '2026-10-03 06:59:47', '2026-10-03 06:59:47', NULL, '10000301', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(302, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'CAM G KM138 ZH', '1', 'CAM GEAR KM138 ZH', 'کیم گراری  ZH KM138', NULL, '0', 0, '2026-10-03 07:02:15', '2026-10-03 07:02:15', NULL, '10000302', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(303, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'CAM G LD FT', '1', 'CAM GEAR LD FT', 'کیم گراری  FT LD', NULL, '0', 0, '2026-10-03 07:02:56', '2026-10-03 07:02:56', NULL, '10000303', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(304, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'CAM G LD ZH', '1', 'CAM GEAR LD ZH', 'کیم گراری  ZH LD', NULL, '0', 0, '2026-10-03 07:03:43', '2026-10-03 07:03:43', NULL, '10000304', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(305, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'CAM GEAR ST ZH', '1', 'CAM GEAR ST ZH', 'کیم گراری  ZH ST', NULL, '0', 0, '2026-10-03 07:04:37', '2026-10-03 07:04:37', NULL, '10000305', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(306, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CAM G KM160', '1', 'CAM GEAR KM160', 'کیم گراری  KM160', NULL, '0', 0, '2026-10-03 07:06:14', '2026-10-03 07:06:14', NULL, '10000306', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(307, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CAM G KM186', '1', 'CAM GEAR KM186', 'کیم گراری  KM186', NULL, '0', 0, '2026-10-03 07:06:55', '2026-10-03 07:06:55', NULL, '10000307', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(308, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CAM G LR4105', '1', 'CAM GEAR LR4105', 'کیم گراری  LR4105', NULL, '0', 0, '2026-10-03 07:07:36', '2026-10-03 07:07:36', NULL, '10000308', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(309, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C GUIDE 10HP', '1', 'CAM GUIDE 10HP', 'کیم گائیڈ  10HP', NULL, '0', 0, '2026-10-03 07:08:59', '2026-10-03 07:08:59', NULL, '10000309', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(310, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C GUIDE 4HP', '1', 'CAM GUIDE 4HP', 'کیم گائیڈ  4HP', NULL, '0', 0, '2026-10-03 07:09:43', '2026-10-03 07:09:43', NULL, '10000310', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(311, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C GUIDE 6HP', '1', 'CAM GUIDE 6HP', 'کیم گائیڈ  R175', NULL, '0', 0, '2026-10-03 07:10:26', '2026-10-03 07:10:26', NULL, '10000311', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(312, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C GUIDE K4100', '1', 'CAM GUIDE K4100', 'کیم گائیڈ  K4100', NULL, '0', 0, '2026-10-03 07:11:08', '2026-10-03 07:11:08', NULL, '10000312', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(313, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C GUIDE LR4105', '1', 'CAM GUIDE LR4105', 'کیم گائیڈ  LR4105', NULL, '0', 0, '2026-10-03 07:11:49', '2026-10-03 07:11:49', NULL, '10000313', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', NULL),
(314, 4, '10', '1', NULL, 23, 1, 1, 'profile_only', 'C GUIDE ST CKD', '1', 'CAM GUIDE ST (CKD)', 'کیم گائیڈ  CKD ST', NULL, '0', 0, '2026-10-03 07:13:09', '2026-10-03 07:13:09', NULL, '10000314', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(315, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C GUIDE ST NTR', '2', 'CAM GUIDE ST NTR', 'کیم گائیڈ  NTR ST', NULL, '0', 0, '2026-10-03 07:13:52', '2026-10-03 07:13:52', NULL, '10000315', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(316, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CP LD', '1', 'CAM PLATE LD', 'کیم پلیٹ LD', NULL, '0', 0, '2026-10-03 07:14:53', '2026-10-03 07:14:53', NULL, '10000316', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(317, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 10HP YM', '1', 'CAM SHAFT 10HP YM', 'کیم شافٹ YM 10HP', NULL, '0', 0, '2026-10-03 07:16:39', '2026-10-03 07:16:39', NULL, '10000317', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(318, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 12DT YM', '1', 'CAM SHAFT 12DT YM', 'کیم شافٹ  YM 12DT', NULL, '0', 0, '2026-10-03 07:17:57', '2026-10-03 07:17:57', NULL, '10000318', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(319, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 12DT YM', '1', 'CAM SHAFT 12DT YM', 'کیم شافٹ  YM 12DT', NULL, '0', 0, '2026-10-03 07:17:57', '2026-10-03 07:17:57', NULL, '10000318', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(320, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 12HP YM', '1', 'CAM SHAFT 12HP YM', 'کیم شافٹ YM 12HP', NULL, '0', 0, '2026-10-03 07:18:37', '2026-10-03 07:18:37', NULL, '10000320', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(321, 4, '10', '1', NULL, 11, 1, 1, 'profile_only', 'CS 16HP JG', '1', 'CAM SHAFT 16HP JG', 'کیم شافٹ  JG 16HP', NULL, '0', 0, '2026-10-03 07:19:26', '2026-10-03 07:19:26', NULL, '10000321', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(322, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CS 16HP NTR', '1', 'CAM SHAFT 16HP NTR', 'کیم شافٹ  NTR 16HP', NULL, '0', 0, '2026-10-03 07:20:06', '2026-10-03 07:20:06', NULL, '10000322', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(323, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 16HP YM BS', '1', 'CAM SHAFT 16HP YM (BS)', 'کیم شافٹ باریک سرا YM 16HP', NULL, '0', 0, '2026-10-03 07:21:36', '2026-10-03 07:21:36', NULL, '10000323', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(324, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 16HP YM MS', '1', 'CAM SHAFT 16HP YM (MS)', 'کیم شافٹ موٹا سرا YM 16HP', NULL, '0', 0, '2026-10-03 07:22:42', '2026-10-03 07:22:42', NULL, '10000324', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(325, 4, '10', '1', NULL, 11, 1, 1, 'profile_only', 'CS 18HP JG', '1', 'CAM SHAFT 18HP JG', 'کیم شافٹ  JG 18', NULL, '0', 0, '2026-10-03 07:23:39', '2026-10-03 07:23:39', NULL, '10000325', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(326, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 18HP YM BS', '1', 'CAM SHAFT 18HP YM (BS)', 'کیم شافٹ باریک سرا YM 18HP', NULL, '0', 0, '2026-10-03 07:24:37', '2026-10-03 07:24:37', NULL, '10000326', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(327, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 18HP YM MS', '1', 'CAM SHAFT 18HP YM (MS)', 'کیم شافٹ موٹا سرا YM 18HP', NULL, '0', 0, '2026-10-03 07:25:38', '2026-10-03 07:25:38', NULL, '10000327', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(328, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 20DF YM', '1', 'CAM SHAFT 20DF YM', 'کیم شافٹ YM 20DF', NULL, '0', 0, '2026-10-03 07:26:40', '2026-10-03 07:26:40', NULL, '10000328', NULL, '0', NULL, '20DF', '8409-9999', 'Standard', '0', '0', '0', 1),
(329, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 20DT YM', '1', 'CAM SHAFT 20DT YM', 'کیم شافٹ YM 20DT', NULL, '0', 0, '2026-10-03 07:27:32', '2026-10-03 07:27:32', NULL, '10000329', NULL, '0', NULL, '20DT', '8409-9999', 'Standard', '0', '0', '0', NULL),
(330, 4, '10', '1', NULL, 11, 1, 1, 'profile_only', 'CS 25HP JG', '1', 'CAM SHAFT 25HP JG', 'کیم شافٹ  JG 25HP', NULL, '0', 0, '2026-10-03 07:28:13', '2026-10-03 07:28:13', NULL, '10000330', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(331, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CS 25HP NTR', '1', 'CAM SHAFT 25HP NTR', 'کیم شافٹ  NTR 25HP', NULL, '0', 0, '2026-10-03 07:28:54', '2026-10-03 07:28:54', NULL, '10000331', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(332, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 25HP YM BS', '1', 'CAM SHAFT 25HP YM (BS)', 'کیم شافٹ باریک سرا YM 25HP', NULL, '0', 0, '2026-10-03 07:30:14', '2026-10-03 07:30:14', NULL, '10000332', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(333, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 25HP YM MS', '1', 'CAM SHAFT 25HP YM (MS)', 'کیم شافٹ موٹا سرا YM 25HP', NULL, '0', 0, '2026-10-03 07:31:15', '2026-10-03 07:31:15', NULL, '10000333', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(334, 4, '10', '1', NULL, 11, 1, 1, 'profile_only', 'CS 25LD JG', '1', 'CAM SHAFT 25LD JG', 'کیم شافٹ  JG 25LD', NULL, '0', 0, '2026-10-03 07:32:15', '2026-10-03 07:32:15', NULL, '10000334', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(335, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CS 25LD NTR', '1', 'CAM SHAFT 25LD NTR', 'کیم شافٹ  NTR 25LD', NULL, '0', 0, '2026-10-03 07:32:56', '2026-10-03 07:32:56', NULL, '10000335', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(336, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 25LD YM', '1', 'CAM SHAFT 25LD YM', 'کیم شافٹ YM 25LD', NULL, '0', 0, '2026-10-03 07:33:49', '2026-10-03 07:33:49', NULL, '10000336', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(337, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 4HP YM', '1', 'CAM SHAFT 4HP YM', 'کیم شافٹ  YM 4HP', NULL, '0', 0, '2026-10-03 07:34:37', '2026-10-03 07:34:37', NULL, '10000337', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(338, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS 6HP YM', '1', 'CAM SHAFT 6HP YM', 'کیم شافٹ  YM R175', NULL, '0', 0, '2026-10-03 07:35:23', '2026-10-03 07:35:23', NULL, '10000338', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(339, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS K4100 YM', '1', 'CAM SHAFT K4100 YM', 'کیم شافٹ  YM K4100', NULL, '0', 0, '2026-10-03 07:36:20', '2026-10-03 07:36:20', NULL, '10000339', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(340, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS KM138 YM', '1', 'CAM SHAFT KM138 YM', 'کیم شافٹ  YM KM138', NULL, '0', 0, '2026-10-03 07:37:08', '2026-10-03 07:37:08', NULL, '10000340', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(341, 4, '10', '1', NULL, 11, 1, 1, 'profile_only', 'CS KM160 JG', '1', 'CAM SHAFT KM160 JG', 'کیم شافٹ  JG KM160', NULL, '0', 0, '2026-10-03 07:38:03', '2026-10-03 07:38:03', NULL, '10000341', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(342, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS KM160 YM', '1', 'CAM SHAFT KM160 YM', 'کیم شافٹ  YM KM160', NULL, '0', 0, '2026-10-03 07:39:37', '2026-10-03 07:39:37', NULL, '10000342', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(343, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS KM186 YM', '1', 'CAM SHAFT KM186 YM', 'کیم شافٹ  YM KM186', NULL, '0', 0, '2026-10-03 07:40:27', '2026-10-03 07:40:27', NULL, '10000343', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(344, 4, '10', '1', NULL, 11, 1, 1, 'profile_only', 'CS KM186 JG', '1', 'CAM SHAFT KM186 JG', 'کیم شافٹ  JG KM186', NULL, '0', 0, '2026-10-03 07:41:09', '2026-10-03 07:41:09', NULL, '10000344', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', NULL),
(345, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS LR4105 YM', '1', 'CAM SHAFT LR4105 YM', 'کیم شافٹ  YM LR4105', NULL, '0', 0, '2026-10-03 07:41:56', '2026-10-03 07:41:56', NULL, '10000345', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(346, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS LR6105 YM', '1', 'CAM SHAFT LR6105 YM', 'کیم شافٹ  YM LR6105', NULL, '0', 0, '2026-10-03 07:42:44', '2026-10-03 07:42:44', NULL, '10000346', NULL, '0', NULL, 'LR6105', '8409-9999', 'Standard', '0', '0', '0', 1),
(347, 4, '10', '1', NULL, 24, 1, 1, 'profile_only', 'CS SD1120 YM', '1', 'CAM SHAFT SD1120 YM', 'کیم شافٹ  YM SD1120', NULL, '0', 0, '2026-10-03 07:43:22', '2026-10-03 07:43:22', NULL, '10000347', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(348, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CF BT NTR', '1', 'CHAMBER FILTER NTR (W/TIKKI)', 'چیمبر فلٹر بعمہ ٹکی NTR ST', NULL, '0', 0, '2026-10-03 08:34:06', '2026-10-03 08:34:06', NULL, '10000348', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(349, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'THC LR4105 000', '2', 'THRUSHT CARA LR4105 000', 'تھرسٹ کڑہ  000 LR4105', NULL, '0', 0, '2026-10-03 08:36:57', '2026-10-03 08:36:57', NULL, '10000349', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(350, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CT 10HP', '1', 'CHAMBER TAPPA 10HP', 'چیمبر ٹاپہ  EM185', NULL, '0', 0, '2026-10-03 08:38:16', '2026-10-03 08:38:16', NULL, '10000350', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(351, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CT DT', '1', 'CHAMBER TAPPA DT', 'چیمبر ٹاپہ DT', NULL, '0', 0, '2026-10-03 08:39:20', '2026-10-03 08:39:20', NULL, '10000351', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(352, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CW SD1120', '1', 'CHAN WEIGHT SD1120 CHINA', 'چن ویٹ چائینہ  SD1120', NULL, '0', 0, '2026-10-03 08:41:38', '2026-10-03 08:41:38', NULL, '10000352', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(353, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CW ST C', '1', 'CHAN WEIGHT ST CHINA', 'چن ویٹ چائینہ ST', NULL, '0', 0, '2026-10-03 08:42:22', '2026-10-03 08:42:22', NULL, '10000353', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', NULL),
(354, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHF DT S', '1', 'CHAPNI FILTER DT (SMALL)', 'چمنی فلٹر سمال چائینہ DT', NULL, '0', 0, '2026-10-03 08:44:14', '2026-10-03 08:44:14', NULL, '10000354', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(355, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHF ST C', '1', 'CHAPNI FILTER ST (COMPLETE)', 'چمنی فلٹر مکمل چائینہ ST', NULL, '0', 0, '2026-10-03 08:45:38', '2026-10-03 08:45:38', NULL, '10000355', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(356, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH 10HP', '1', 'CHERI 10HP', 'چڑی چائینہ 10HP', NULL, '0', 0, '2026-10-03 08:46:58', '2026-10-03 08:46:58', NULL, '10000356', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(357, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH 16HP', '1', 'CHERI 16HP', 'چڑی چائینہ 16HP', NULL, '0', 0, '2026-10-03 08:47:48', '2026-10-03 08:47:48', NULL, '10000357', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(358, 4, '10', '1', NULL, 15, 1, 1, 'profile_only', 'CH 16HP LF', '2', 'CHERI 16HP LF', 'چڑی چائینہ LF 16HP', NULL, '0', 0, '2026-10-03 08:48:26', '2026-10-03 08:48:26', NULL, '10000358', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(359, 4, '10', '1', '3', 1, 1, 1, 'profile_only', 'CH 16HP NTR', '1', 'CHERI 16HP NTR', 'چڑی  NTR 16HP', NULL, '0', 0, '2026-10-03 08:49:09', '2026-10-03 08:51:47', NULL, '10000359', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(360, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH 18', '1', 'CHERI 18HP', 'چڑی چائینہ 18HP', NULL, '0', 0, '2026-10-03 08:49:46', '2026-10-03 08:49:46', NULL, '10000360', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(361, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CH 18 NTR', '1', 'CHERI 18HP NTR', 'چڑی NTR 18HP', NULL, '0', 0, '2026-10-03 08:50:25', '2026-10-03 08:50:25', NULL, '10000361', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(362, 4, '10', '1', NULL, 15, 1, 1, 'profile_only', 'CH 18HP LF', '1', 'CHERI 18HP LF', 'چڑی LF 18HP', NULL, '0', 0, '2026-10-03 08:51:12', '2026-10-03 08:51:12', NULL, '10000362', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(363, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH 4HP', '1', 'CHERI 4HP', 'چڑی چائینہ 4HP', NULL, '0', 0, '2026-10-05 04:19:48', '2026-10-05 04:19:48', NULL, '10000363', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(364, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH 6HP', '1', 'CHERI 6HP CHINA', 'چڑی چائینہ 16HP', NULL, '0', 0, '2026-10-05 04:21:29', '2026-10-05 04:21:29', NULL, '10000364', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(365, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CH 6HP NTR', '1', 'CHERI 6HP NTR', 'چڑی چائینہ  NTR 16HP', NULL, '0', 0, '2026-10-05 04:23:25', '2026-10-05 04:23:25', NULL, '10000365', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(366, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH PIN 10HP', '1', 'CHERI PIN 10HP', 'چڑی پن چائینہ 10HP', NULL, '0', 0, '2026-10-05 04:25:34', '2026-10-05 04:25:34', NULL, '10000366', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(367, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH PIN 4HP', '1', 'CHERI PIN 4HP', 'چڑی پن چائینہ 4HP', NULL, '0', 0, '2026-10-05 04:26:22', '2026-10-05 04:26:22', NULL, '10000367', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(368, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH SD1120', '1', 'CHERI SD1120', 'چڑی چائینہ  SD1120', NULL, '0', 0, '2026-10-05 04:27:22', '2026-10-05 04:27:22', NULL, '10000368', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(369, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHB 10HP', '1', 'CHERI BOLT 10HP CHINA', 'چڑی بولٹ چائینہ 10HP', NULL, '0', 0, '2026-10-05 04:29:11', '2026-10-05 04:29:11', NULL, '10000369', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(370, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHB 16HP', '1', 'CHERI BOLT 16HP CHINA', 'چڑی بولٹ چائینہ 16HP', NULL, '0', 0, '2026-10-05 04:30:10', '2026-10-05 04:30:10', NULL, '10000370', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(371, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHB 18HP', '1', 'CHERI BOLT 18HP  CHINA', 'چڑی بولٹ چائینہ 18HP', NULL, '0', 0, '2026-10-05 04:31:07', '2026-10-05 04:31:07', NULL, '10000371', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(372, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHB 4HP', '1', 'CHERI BOLT 4HP CHINA', 'چڑی بولٹ چائینہ 4HP', NULL, '0', 0, '2026-10-05 04:31:49', '2026-10-05 04:31:49', NULL, '10000372', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(373, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHB 6HP', '1', 'CHERI BOLT 6HP CHINA', 'چڑی بولٹ چائینہ R175', NULL, '0', 0, '2026-10-05 04:32:49', '2026-10-05 04:32:49', NULL, '10000373', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(374, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHB SD1120', '1', 'CHERI BOLT SD1120 CHINA', 'چڑی بولٹ چائینہ SD1120', NULL, '0', 0, '2026-10-05 04:33:57', '2026-10-05 04:33:57', NULL, '10000374', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(375, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHB SD1125', '1', 'CHERI BOLT SD1125', 'چڑی بولٹ چائینہ  SD1125', NULL, '0', 0, '2026-10-05 04:34:57', '2026-10-05 04:34:57', NULL, '10000375', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(376, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH BUSH 16HP', '1', 'CHERI BUSH 16HP', 'چڑی بش چائینہ 16HP', NULL, '0', 0, '2026-10-05 04:36:32', '2026-10-05 04:36:32', NULL, '10000376', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(377, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH BUSH 18HP', '1', 'CHERI BUSH 18HP', 'چڑی بش چائینہ 18HP', NULL, '0', 0, '2026-10-05 04:37:17', '2026-10-05 04:37:17', NULL, '10000377', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(378, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH BUSH 6HP', '1', 'CHERI BUSH 6HP', 'چڑی بش چائینہ R175', NULL, '0', 0, '2026-10-05 04:38:06', '2026-10-05 04:38:06', NULL, '10000378', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(379, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHL 16HP', '1', 'CHERI LOCK 16HP', 'چڑی لاک چائینہ 16HP', NULL, '0', 0, '2026-10-05 04:39:18', '2026-10-05 04:39:18', NULL, '10000379', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(380, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHL 18HP', '1', 'CHERI LOCK 18HP', 'چڑی لاک چائینہ 18HP', NULL, '0', 0, '2026-10-05 04:40:08', '2026-10-05 04:40:08', NULL, '10000380', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(381, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHL 4HP', '1', 'CHERI LOCK 4HP', 'چڑی لاک چائینہ 4HP', NULL, '0', 0, '2026-10-05 04:40:51', '2026-10-05 04:40:51', NULL, '10000381', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(382, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CHL SD1120', '1', 'CHERI LOCK SD1120', 'چڑی لاک چائینہ SD1120', NULL, '0', 0, '2026-10-05 04:41:53', '2026-10-05 04:41:53', NULL, '10000382', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(383, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH PIN 12HP', '1', 'CHERI PIN 12HP', 'چڑی پن چائینہ 12HP', NULL, '0', 0, '2026-10-05 04:43:23', '2026-10-05 04:43:23', NULL, '10000383', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(384, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH PIN 16HP', '1', 'CHERI PIN 16HP', 'چڑی پن چائینہ 16HP', NULL, '0', 0, '2026-10-05 04:44:12', '2026-10-05 04:44:12', NULL, '10000384', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1);
INSERT INTO `products` (`id`, `branch_id`, `creater_id`, `category_id`, `sub_category_id`, `brand_id`, `is_part`, `is_assembled`, `completion_status`, `item_code`, `unit_id`, `item_name`, `item_name_urdu`, `color`, `price`, `alert_quantity`, `created_at`, `updated_at`, `deleted_at`, `barcode_path`, `initial_stock`, `wholesale_price`, `image`, `model`, `hs_code`, `pack_type`, `pack_qty`, `piece_per_pack`, `loose_piece`, `type_id`) VALUES
(385, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH PIN 20HP', '1', 'CHERI PIN 20HP', 'چڑی پن چائینہ 20HP', NULL, '0', 0, '2026-10-05 04:45:03', '2026-10-05 04:45:03', NULL, '10000385', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(386, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH PIN 6HP', '1', 'CHERI PIN 6HP', 'چڑی پن چائینہ R175', NULL, '0', 0, '2026-10-05 04:46:09', '2026-10-05 04:46:09', NULL, '10000386', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(387, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CH PIN SD1120', '1', 'CHERI PIN SD1120', 'چڑی پن چائینہ SD1120', NULL, '0', 0, '2026-10-05 04:47:21', '2026-10-05 04:47:21', NULL, '10000387', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(388, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 5HP', '1', 'CONNECTING  ROD 5HP', 'کنکٹنگ راڈ R175-II', NULL, '0', 0, '2026-10-05 04:52:28', '2026-10-05 04:52:28', NULL, '10000388', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(389, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CR KM148 NTR', '1', 'CONNECTING  ROD KM148 NTR', 'کنکٹنگ راڈ  KM148', NULL, '0', 0, '2026-10-05 04:54:00', '2026-10-05 04:54:00', NULL, '10000389', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(390, 4, '10', '1', '3', 21, 1, 1, 'profile_only', 'CR 10HP', '1', 'CONNECTING  ROD 10HP', 'کنکٹنگ راڈ چائینہ  10HP', NULL, '0', 0, '2026-10-05 04:55:50', '2026-10-05 04:57:32', NULL, '10000390', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(391, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 12DT', '1', 'CONNECTING  ROD 12DT', 'کنکٹنگ راڈ چائینہ  12DT', NULL, '0', 0, '2026-10-05 04:57:02', '2026-10-05 04:57:02', NULL, '10000391', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(392, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 16HP', '1', 'CONNECTING  ROD 16HP', 'کنکٹنگ راڈ چائینہ  16HP', NULL, '0', 0, '2026-10-05 04:58:24', '2026-10-05 04:58:24', NULL, '10000392', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(393, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 16HP NTR', '1', 'CONNECTING  ROD 16HP NTR', 'کنکٹنگ راڈ  NTR 16HP', NULL, '0', 0, '2026-10-05 04:59:40', '2026-10-05 04:59:40', NULL, '10000393', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(394, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 18HP', '1', 'CONNECTING  ROD 18HP', 'کنکٹنگ راڈ چائینہ 18HP', NULL, '0', 0, '2026-10-05 05:01:15', '2026-10-05 05:01:15', NULL, '10000394', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(395, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 18HP NTR', '1', 'CONNECTING ROD 18HP NTR', 'کنکٹنگ راڈ NTR 18HP', NULL, '0', 0, '2026-10-05 05:02:09', '2026-10-05 05:02:09', NULL, '10000395', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(396, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 20HP', '1', 'CONNECTING  ROD 20HP', 'کنکٹنگ راڈ چائینہ 20HP', NULL, '0', 0, '2026-10-05 05:02:55', '2026-10-05 05:02:55', NULL, '10000396', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(397, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CR 20HP NTR', '1', 'CONNECTING  ROD 20HP', 'کنکٹنگ راڈ  NTR 20HP', NULL, '0', 0, '2026-10-05 07:20:43', '2026-10-05 07:20:43', NULL, '10000397', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(398, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 20LD', '1', 'CONNECTING  ROD 20LD CHINA', 'کنکٹنگ راڈ چائینہ  20LD', NULL, '0', 0, '2026-10-05 07:21:20', '2026-10-05 07:21:20', NULL, '10000398', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(399, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CR 20LD NTR', '2', 'CONNECTING  ROD 20LD NTR', 'کنکٹنگ راڈ  NTR 20LD', NULL, '0', 0, '2026-10-05 07:22:04', '2026-10-05 07:22:04', NULL, '10000399', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(400, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 24HP', '1', 'CONNECTING  ROD 24HP', 'کنکٹنگ راڈ چائینہ  2105', NULL, '0', 0, '2026-10-05 07:23:23', '2026-10-05 07:23:23', NULL, '10000400', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(401, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 2110', '1', 'CONNECTING  ROD 2110', 'کنکٹنگ راڈ چائینہ  2110', NULL, '0', 0, '2026-10-05 07:24:05', '2026-10-05 07:24:05', NULL, '10000401', NULL, '0', NULL, '2110', '8409-9999', 'Standard', '0', '0', '0', 1),
(402, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 25HP', '1', 'CONNECTING ROD 25HP', 'کنکٹنگ راڈ چائینہ 25HP', NULL, '0', 0, '2026-10-05 07:24:52', '2026-10-05 07:24:52', NULL, '10000402', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(403, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CR 25HP NTR', '1', 'CONNECTING  ROD 25HP NTR', 'کنکٹنگ راڈ  NTR 25HP', NULL, '0', 0, '2026-10-05 07:25:44', '2026-10-05 07:25:44', NULL, '10000403', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(404, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 4HP', '1', 'CONNECTING  ROD 4HP', 'کنکٹنگ راڈ چائینہ  4HP', NULL, '0', 0, '2026-10-05 07:26:37', '2026-10-05 07:26:37', NULL, '10000404', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(405, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR 6HP', '1', 'CONNECTING  ROD 6HP', 'کنکٹنگ راڈ چائینہ R175', NULL, '0', 0, '2026-10-05 07:27:17', '2026-10-05 07:27:17', NULL, '10000405', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(406, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR KM138', '1', 'CONNECTING  ROD KM138', 'کنکٹنگ راڈ چائینہ  KM138', NULL, '0', 0, '2026-10-05 07:28:13', '2026-10-05 07:28:13', NULL, '10000406', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(407, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CR KM138 NTR', '1', 'CONNECTING  ROD KM138 NTR', 'کنکٹنگ راڈ  NTR KM138', NULL, '0', 0, '2026-10-05 07:29:01', '2026-10-05 07:29:01', NULL, '10000407', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(408, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR KM148', '1', 'CONNECTING  ROD KM148', 'کنکٹنگ راڈ چائینہ  KM148', NULL, '0', 0, '2026-10-05 07:30:19', '2026-10-05 07:30:19', NULL, '10000408', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(409, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR KM186', '1', 'CONNECTING  ROD KM186', 'کنکٹنگ راڈ چائینہ  KM186', NULL, '0', 0, '2026-10-05 07:31:26', '2026-10-05 07:31:26', NULL, '10000409', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(410, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CR KM186 NTR', '1', 'CONNECTING  ROD KM186 NTR', 'کنکٹنگ راڈ چائینہ  NTR KM186', NULL, '0', 0, '2026-10-05 07:32:05', '2026-10-05 07:32:05', NULL, '10000410', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(411, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR LR4105', '1', 'CONNECTING  ROD LR4105', 'کنکٹنگ راڈ چائینہ  LR4105', NULL, '0', 0, '2026-10-05 07:32:56', '2026-10-05 07:32:56', NULL, '10000411', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(412, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR SD1120', '1', 'CONNECTING  ROD SD1120', 'کنکٹنگ راڈ چائینہ  SD1120', NULL, '0', 0, '2026-10-05 07:35:44', '2026-10-05 07:35:44', NULL, '10000412', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(413, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR SD1125', '1', 'CONNECTING ROD SD1125', 'کنکٹنگ راڈ چائینہ SD1125', NULL, '0', 0, '2026-10-05 07:36:50', '2026-10-05 07:36:50', NULL, '10000413', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(414, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR ZH1125', '1', 'CONNECTING ROD ZH1125', 'کنکٹنگ راڈ چائینہ ZH1125', NULL, '0', 0, '2026-10-05 07:37:33', '2026-10-05 07:37:33', NULL, '10000414', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(415, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB 16', '1', 'CONNECTING ROD BUSH 16HP', 'کنکٹنگ راڈ بش چائینہ 16HP', NULL, '0', 0, '2026-10-05 07:39:30', '2026-10-05 07:39:30', NULL, '10000415', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(416, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB KM148', '1', 'CONNECTING ROD BUSH KM148', 'کنکٹنگ راڈ بش چائینہ KM148', NULL, '0', 0, '2026-10-05 07:40:46', '2026-10-05 07:40:46', NULL, '10000416', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(417, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR BOLT 16HP', '1', 'CONNECTING ROD BOLT 16HP', 'کنکٹنگ راڈ بولٹ چائینہ 16HP', NULL, '0', 0, '2026-10-05 07:42:19', '2026-10-05 07:42:19', NULL, '10000417', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(418, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR BOLT 6HP', '1', 'CONNECTING ROD BOLT 6HP', 'کنکٹنگ راڈ بولٹ چائینہ R175', NULL, '0', 0, '2026-10-05 07:43:19', '2026-10-05 07:43:19', NULL, '10000418', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(419, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR BOLT 4HP', '1', 'CONNECTING ROD BOLT 4HP', 'کنکٹنگ راڈ بولٹ چائینہ  4HP', NULL, '0', 0, '2026-10-05 08:15:33', '2026-10-05 08:15:33', NULL, '10000419', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(420, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR BOLT KM186', '1', 'CONNECTING ROD BOLT KM186', 'کنکٹنگ راڈ بولٹ چائینہ  KM186', NULL, '0', 0, '2026-10-05 08:16:22', '2026-10-05 08:16:22', NULL, '10000420', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(421, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CR BOLT LD', '1', 'CONNECTING ROD BOLT LD', 'کنکٹنگ راڈ بولٹ چائینہ  LD', NULL, '0', 0, '2026-10-05 08:17:06', '2026-10-05 08:17:06', NULL, '10000421', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(422, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB 20HP', '1', 'CONNECTING ROD BUSH 20HP', 'کنکٹنگ راڈ بش چائینہ  20HP', NULL, '0', 0, '2026-10-05 08:19:43', '2026-10-05 08:19:43', NULL, '10000422', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(423, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB 25HP', '1', 'CONNECTING ROD BUSH 25HP', 'کنکٹنگ راڈ بش چائینہ  25HP', NULL, '0', 0, '2026-10-05 08:20:58', '2026-10-05 08:20:58', NULL, '10000423', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(424, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB 4HP', '1', 'CONNECTING ROD BUSH 4HP', 'کنکٹنگ راڈ بش چائینہ 4HP', NULL, '0', 0, '2026-10-05 08:21:41', '2026-10-05 08:21:41', NULL, '10000424', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(425, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB 6HP', '1', 'CONNECTING ROD BUSH 6HP', 'کنکٹنگ راڈ بش چائینہ  R175', NULL, '0', 0, '2026-10-05 08:22:23', '2026-10-05 08:22:23', NULL, '10000425', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(426, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB 10HP', '1', 'CONNECTING ROD BUSH 10HP', 'کنکٹنگ راڈ بش چائینہ  10HP', NULL, '0', 0, '2026-10-05 08:23:05', '2026-10-05 08:23:05', NULL, '10000426', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(427, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB KM186', '1', 'CONNECTING ROD BUSH KM186', 'کنکٹنگ راڈ بش چائینہ  KM186', NULL, '0', 0, '2026-10-05 08:25:18', '2026-10-05 08:25:18', NULL, '10000427', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(428, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB LR4105', '1', 'CONNECTING ROD BUSH LR4105', 'کنکٹنگ راڈ بش چائینہ  LR4105', NULL, '0', 0, '2026-10-05 08:26:05', '2026-10-05 08:26:05', NULL, '10000428', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(429, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CRB ZH1125', '1', 'CONNECTING ROD BUSH ZH1125', 'کنکٹنگ راڈ بش چائینہ  ZH1125', NULL, '0', 0, '2026-10-05 08:26:51', '2026-10-05 08:26:51', NULL, '10000429', NULL, '0', NULL, 'ZH1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(430, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CG KM160', '1', 'CRANK GEAR KM160', 'کرینک گراری  KM160', NULL, '0', 0, '2026-10-05 08:28:31', '2026-10-05 08:28:31', NULL, '10000430', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(431, 4, '10', '1', NULL, 25, 1, 1, 'profile_only', 'C 10HP JL', '1', 'CRANK 10HP JL', 'کرینک  JL 10HP', NULL, '0', 0, '2026-10-05 08:30:11', '2026-10-05 08:30:11', NULL, '10000431', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(432, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 12DT NTR', '1', 'CRANK 12DT NTR', 'کرینک NTR 12DT', NULL, '0', 0, '2026-10-05 08:31:24', '2026-10-05 08:31:24', NULL, '10000432', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(433, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 12HP CG', '1', 'CRANK 12HP CG', 'کرینک  CG 12HP', NULL, '0', 0, '2026-10-05 08:32:15', '2026-10-05 08:32:15', NULL, '10000433', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(434, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C 12HP CH', '1', 'CRANK 12HP CH', 'کرینک CH 12HP', NULL, '0', 0, '2026-10-05 08:34:46', '2026-10-05 08:34:46', NULL, '10000434', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(435, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 12HP NTR', '1', 'CRANK 12HP NTR', 'کرینک  NTR 12HP', NULL, '0', 0, '2026-10-05 08:35:29', '2026-10-05 08:35:29', NULL, '10000435', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', NULL),
(436, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 16HP CG', '1', 'CRANK 16HP CG', 'کرینک  CG 16HP', NULL, '0', 0, '2026-10-05 08:36:18', '2026-10-05 08:36:18', NULL, '10000436', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(437, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 16HP CG FW', '1', 'CRANK 16HP CG (FIX WEIGHT)', 'کرینک فکس ویٹ CG 16HP', NULL, '0', 0, '2026-10-05 08:37:58', '2026-10-05 08:37:58', NULL, '10000437', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(438, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C 16HP CH', '1', 'CRANK 16HP CH', 'کرینک  CH 16HP', NULL, '0', 0, '2026-10-05 08:41:46', '2026-10-05 08:41:46', NULL, '10000438', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(439, 4, '10', '1', NULL, 26, 1, 1, 'profile_only', 'C 16HP JS', '1', 'CRANK 16HP JS', 'کرینک JS 16HP', NULL, '0', 0, '2026-10-05 08:43:26', '2026-10-05 08:43:26', NULL, '10000439', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(440, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 16HP NTR', '1', 'CRANK 16HP NTR', 'کرینک  NTR 16HP', NULL, '0', 0, '2026-10-05 08:44:16', '2026-10-05 08:44:16', NULL, '10000440', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(441, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 16HP NTR FW', '1', 'CRANK 16HP NTR (FIX WEIGHT)', 'کرینک فکس ویٹ NTR 16HP', NULL, '0', 0, '2026-10-05 08:45:35', '2026-10-05 08:45:35', NULL, '10000441', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(442, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 18DT NTR', '1', 'CRANK 18DT NTR', 'کرینک NTR 18DT', NULL, '0', 0, '2026-10-05 08:46:35', '2026-10-05 08:46:35', NULL, '10000442', NULL, '0', NULL, '18DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(443, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 18HP CG', '1', 'CRANK 18HP CG', 'کرینک  CG 18HP', NULL, '0', 0, '2026-10-05 08:47:34', '2026-10-05 08:47:34', NULL, '10000443', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(444, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 18HP NTR', '1', 'CRANK 18HP NTR', 'کرینک NTR 18HP', NULL, '0', 0, '2026-10-05 08:48:24', '2026-10-05 08:48:24', NULL, '10000444', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(445, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 20DF NTR', '1', 'CRANK 20DF NTR', 'کرینک  NTR 20DF', NULL, '0', 0, '2026-10-05 08:49:50', '2026-10-05 08:49:50', NULL, '10000445', NULL, '0', NULL, '20DF', '8409-9999', 'Standard', '0', '0', '0', 1),
(446, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 20DT NTR', '1', 'CRANK 20DT NTR', 'کرینک  NTR 20DT', NULL, '0', 0, '2026-10-05 08:50:38', '2026-10-05 08:50:38', NULL, '10000446', NULL, '0', NULL, '20DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(447, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 20HO CG', '1', 'CRANK 20HP CG', 'کرینک CG 20HP', NULL, '0', 0, '2026-10-05 08:51:25', '2026-10-05 08:51:25', NULL, '10000447', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(448, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 20HP CG FW', '1', 'CRANK 20HP CG (FIX WEIGHT)', 'کرینک فکس ویٹ CG 20HP', NULL, '0', 0, '2026-10-05 08:52:33', '2026-10-05 08:52:33', NULL, '10000448', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(449, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C 20HP CH', '1', 'CRANK 20HP CH', 'کرینک  CH 20HP', NULL, '0', 0, '2026-10-05 08:53:21', '2026-10-05 08:53:21', NULL, '10000449', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(450, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C 20HP CH FW', '1', 'CRANK 20HP CH (FIX WEIGHT)', 'کرینک فکس ویٹ CH 20HP', NULL, '0', 0, '2026-10-05 08:55:24', '2026-10-05 08:55:24', NULL, '10000450', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', NULL),
(451, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 20HP NTR', '1', 'CRANK 20HP NTR', 'کرینک NTR 20HP', NULL, '0', 0, '2026-10-05 08:56:33', '2026-10-05 08:56:33', NULL, '10000451', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(452, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 20HP NTR C', '1', 'CRANK 20HP NTR (COMP)', 'کرینک مکمل NTR 20HP', NULL, '0', 0, '2026-10-05 09:03:50', '2026-10-05 09:03:50', NULL, '10000452', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(453, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 20HP NTR FW', '1', 'CRANK 20HP NTR (FIX WEIGHT)', 'کرینک فکس ویٹ NTR 20HP', NULL, '0', 0, '2026-10-05 09:05:28', '2026-10-05 09:05:28', NULL, '10000453', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(454, 4, '9', '2', '4', 27, 1, 1, 'complete', 'LONGI 645', '1', 'LONGI HIMO X10 645 (BI)  WATTS', NULL, NULL, '0', 0, '2026-10-05 09:32:12', '2026-10-07 08:00:23', NULL, '10000454', '-30', '0', NULL, '645 W', '8541-4300', 'Standard', '0', '0', '0', 2),
(455, 4, '9', '2', '4', 27, 1, 1, 'complete', 'L 585 H7', '1', 'LONGI HIMO 7  585 WATTS', NULL, NULL, '0', 0, '2026-10-06 03:53:28', '2026-10-07 05:21:23', NULL, '10000455', '2000', '0', NULL, '585W', '8409', 'Standard', '0', '0', '0', 2),
(456, 4, '9', '2', NULL, 28, 1, 1, 'complete', 'C 585W', '1', 'CANADIAN 585 WATTS', NULL, NULL, '0', 0, '2026-10-07 05:22:44', '2026-10-07 07:42:30', NULL, '10000456', '1854', '0', NULL, '585W', '8541-4300', 'Standard', '0', '0', '0', 2),
(457, 4, '9', '2', NULL, 28, 1, 1, 'complete', 'C 620W', '1', 'CANADIAN 620W', NULL, NULL, '0', 0, '2026-10-07 05:23:42', '2026-10-07 07:42:30', NULL, '10000457', '1711', '0', NULL, '620W', '8541-4300', 'Standard', '0', '0', '0', 2),
(458, 4, '9', '2', NULL, 28, 1, 1, 'complete', 'C 630W', '1', 'CANADIAN 630 WATTS', NULL, NULL, '0', 0, '2026-10-07 05:24:35', '2026-10-07 07:42:30', NULL, '10000458', '1312', '0', NULL, '630W', '8541-4300', 'Standard', '0', '0', '0', 2),
(459, 4, '9', '2', NULL, 28, 1, 1, 'complete', 'C 635W', '1', 'CANADIAN 635 WATTS', NULL, NULL, '0', 0, '2026-10-07 05:25:30', '2026-10-07 07:42:30', NULL, '10000459', '27', '0', NULL, '635W', '8541-4300', 'Standard', '0', '0', '0', 2),
(460, 4, '9', '2', NULL, 28, 1, 1, 'complete', 'C 710W', '1', 'CANADIAN 710  WATTS', NULL, NULL, '0', 0, '2026-10-07 05:26:27', '2026-10-07 07:42:30', NULL, '10000460', '804', '0', NULL, '710W', '8541-4300', 'Standard', '0', '0', '0', 2),
(461, 4, '9', '2', NULL, 28, 1, 1, 'complete', 'C 715W', '1', 'CANADIAN 715  WATTS', NULL, NULL, '0', 0, '2026-10-07 05:27:18', '2026-10-07 07:42:30', NULL, '10000461', '87', '0', NULL, '715W', '8541-4300', 'Standard', '0', '0', '0', 2),
(462, 4, '9', '2', NULL, 31, 1, 1, 'complete', 'J 585W', '1', 'JINKO 585 WATTS', NULL, NULL, '0', 0, '2026-10-07 05:28:08', '2026-10-07 07:42:30', NULL, '10000462', '701', '0', NULL, '585W', '8541-4300', 'Standard', '0', '0', '0', 2),
(463, 4, '9', '2', NULL, 31, 1, 1, 'complete', 'J 590W', '1', 'JINKO 590 WATTS', NULL, NULL, '0', 0, '2026-10-07 05:29:00', '2026-10-07 07:42:30', NULL, '10000463', '2', '0', NULL, '590W', '8541-4300', 'Standard', '0', '0', '0', 2),
(464, 4, '9', '2', NULL, 29, 1, 1, 'complete', 'O 585W', '1', 'OSDA 585 WATTS', NULL, NULL, '0', 0, '2026-10-07 05:30:07', '2026-10-07 07:42:31', NULL, '10000464', '3698', '0', NULL, '585W', '8541-4300', 'Standard', '0', '0', '0', 2),
(465, 4, '9', '2', NULL, 30, 1, 1, 'complete', 'A 585W', '1', 'ARM 585 WATTS', NULL, NULL, '0', 0, '2026-10-07 05:32:03', '2026-10-07 07:42:31', NULL, '10000465', '2', '0', NULL, '585W', '8409', 'Standard', '0', '0', '0', 2),
(466, 4, '9', '2', NULL, 6, 1, 1, 'complete', 'T 620W', '1', 'TCL 620 WATTS', NULL, NULL, '0', 0, '2026-10-07 05:32:56', '2026-10-07 07:42:31', NULL, '10000466', '91', '0', NULL, '620W', '8541-4300', 'Standard', '0', '0', '0', 2),
(467, 4, '10', '1', NULL, 23, 1, 1, 'profile_only', 'C 16HP CKD', '1', 'CRANK 16HP CKD', 'کرینک  CKD 16HP', NULL, '0', 0, '2026-10-07 07:18:42', '2026-10-07 07:18:42', NULL, '10000467', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(468, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 16HP NTR D FW', '1', 'CRANK 16HP NTR D (FIX WEIGHT)', 'کرینک فکس ڈائمنڈ  D NTR 16HP', NULL, '0', 0, '2026-10-07 07:23:57', '2026-10-07 07:23:57', NULL, '10000468', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(469, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 18LD CG', '1', 'CRANK 18LD CG', 'کرینک  CG 18LD', NULL, '0', 0, '2026-10-07 07:24:43', '2026-10-07 07:24:43', NULL, '10000469', NULL, '0', NULL, '18LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(470, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 18LD NTR', '1', 'CRANK 18LD NTR', 'کرینک  NTR 18LD', NULL, '0', 0, '2026-10-07 07:35:44', '2026-10-07 07:35:44', NULL, '10000470', NULL, '0', NULL, '18LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(471, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C 20HP K', '1', 'CRANK 20HP KHAN', 'کرینک  KHAN 20HP', NULL, '0', 0, '2026-10-07 07:37:02', '2026-10-07 07:37:02', NULL, '10000471', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(472, 4, '9', '2', NULL, 27, 1, 1, 'complete', 'L 650W  HX10', '1', 'LONGI HIMO X 10 650 WATTS', NULL, NULL, '0', 0, '2026-10-07 07:37:50', '2026-10-07 07:38:32', NULL, '10000471', '976', '0', NULL, 'L 650W', '8541-4300', 'Standard', '0', '0', '0', 2),
(473, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C 2105 80MM', '1', 'CRANK 2105 80MM', 'کرینک  80MM 2105', NULL, '0', 0, '2026-10-07 07:38:30', '2026-10-07 07:38:30', NULL, '10000472', NULL, '0', NULL, '2105', '8409-9999', 'Standard', '0', '0', '0', 1),
(474, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C 2110', '1', 'CRANK 2110', 'کرینک  2110', NULL, '0', 0, '2026-10-07 07:39:15', '2026-10-07 07:39:15', NULL, '10000474', NULL, '0', NULL, '2110', '8409-9999', 'Standard', '0', '0', '0', 1),
(475, 4, '10', '1', NULL, 17, 1, 1, 'profile_only', 'C 23DT R', '1', 'CRANK 23DT RABBIT', 'کرینک  RABBIT 23DT', NULL, '0', 0, '2026-10-07 07:40:07', '2026-10-07 07:40:07', NULL, '10000475', NULL, '0', NULL, '23DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(476, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 23HP CG 6314', '1', 'CRANK 23HP CG 6314', 'کرینک  CG 23HP 6314', NULL, '0', 0, '2026-10-07 07:42:08', '2026-10-07 07:42:08', NULL, '10000476', NULL, '0', NULL, '23HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(477, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 23HP CG 6315', '1', 'CRANK 23HP CG 6315', 'کرینک  CG 23HP 6315', NULL, '0', 0, '2026-10-07 08:01:34', '2026-10-07 08:01:34', NULL, '10000477', NULL, '0', NULL, '23HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(478, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 23HP NTR 6314', '1', 'CRANK 23HP NTR 6314', 'کرینک NTR 23HP 6314', NULL, '0', 0, '2026-10-07 08:02:31', '2026-10-07 08:02:31', NULL, '10000478', NULL, '0', NULL, '23HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(479, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 23HP NTR 6315', '1', 'CRANK 23HP NTR 6315', 'کرینک  NTR 23HP NTR', NULL, '0', 0, '2026-10-07 08:03:17', '2026-10-07 08:03:17', NULL, '10000479', NULL, '0', NULL, '23HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(480, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C 24HP HS', '1', 'CRANK 24HP HANDEL START', 'کرینک  24HP ھینڈل سٹارٹ', NULL, '0', 0, '2026-10-07 08:05:46', '2026-10-07 08:05:46', NULL, '10000480', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(481, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C 25HP CH 6314', '1', 'CRANK 25HP CH 6314', 'کرینک  CH 25HP 6314', NULL, '0', 0, '2026-10-07 08:06:42', '2026-10-07 08:06:42', NULL, '10000481', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(482, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C 25HP CH 6315', '1', 'CRANK 25HP CH 6315', 'کرینک  CH 25HP 6315', NULL, '0', 0, '2026-10-07 08:07:28', '2026-10-07 08:07:28', NULL, '10000482', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(483, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 25HP NTR 6314', '1', 'CRANK 25HP NTR 6314', 'کرینک  NTR 25HP 6314', NULL, '0', 0, '2026-10-07 08:08:52', '2026-10-07 08:08:52', NULL, '10000483', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(484, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 25HP NTR 6315', '1', 'CRANK 25HP NTR 6315', 'کرینک  NTR 25HP 6315', NULL, '0', 0, '2026-10-07 08:09:39', '2026-10-07 08:09:39', NULL, '10000484', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(485, 4, '10', '1', NULL, 32, 1, 1, 'profile_only', 'C 25HP XC 6315', '1', 'CRANK 25HP XC 6315 CKD', 'کرینک  CKD 25HP 6315', NULL, '0', 0, '2026-10-07 08:11:29', '2026-10-07 08:11:29', NULL, '10000485', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(486, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 25LD CG', '1', 'CRANK 25LD CG', 'کرینک  CG 25LD', NULL, '0', 0, '2026-10-07 08:12:51', '2026-10-07 08:12:51', NULL, '10000486', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(487, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C 25LD CH', '1', 'CRANK 25LD CH', 'کرینک  CH 25LD', NULL, '0', 0, '2026-10-07 08:13:32', '2026-10-07 08:13:32', NULL, '10000487', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(488, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 25LD NTR', '1', 'C 25LD NTR', 'کرینک  NTR 25LD', NULL, '0', 0, '2026-10-07 08:14:11', '2026-10-07 08:14:11', NULL, '10000488', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(489, 4, '10', '1', '3', 21, 1, 0, 'profile_only', 'C 295 70MM L', '1', 'CRANK 295 70MM L CH', 'کرینک لمبی چول 70MM 295', NULL, '0', 0, '2026-10-07 08:15:02', '2026-10-07 08:19:44', NULL, '10000489', '0', '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(490, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C 295 70MM D', '1', 'CRANK 295 70MM D WALI', 'کرینک ڈورے والی  70MM 295', NULL, '0', 0, '2026-10-07 08:19:12', '2026-10-07 08:19:12', NULL, '10000490', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(491, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C 295 75MM', '1', 'CRANK 295 75MM', 'کرینک  75MM 295', NULL, '0', 0, '2026-10-07 08:20:28', '2026-10-07 08:20:28', NULL, '10000491', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(492, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 4HP NTR', '1', 'CRANK 4HP NTR', 'کرینک  NTR 4HP', NULL, '0', 0, '2026-10-07 08:21:10', '2026-10-07 08:21:10', NULL, '10000492', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(493, 4, '10', '1', NULL, 11, 1, 1, 'profile_only', 'C 5HP JG', '1', 'CRANK 5HP JG', 'کرینک  JG R175-II', NULL, '0', 0, '2026-10-07 08:22:03', '2026-10-07 08:22:03', NULL, '10000493', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(494, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C 6105 45MM', '1', 'CRANK 6105 45MM', 'کرینک  45MM 6105', NULL, '0', 0, '2026-10-07 08:22:53', '2026-10-07 08:22:53', NULL, '10000494', NULL, '0', NULL, '6105', '8409-9999', 'Standard', '0', '0', '0', 1),
(495, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C 6105 50MM', '1', 'CRANK 6105 50MM', 'کرینک  50MM 6105', NULL, '0', 0, '2026-10-07 08:23:37', '2026-10-07 08:23:37', NULL, '10000495', NULL, '0', NULL, '6105', '8409-9999', 'Standard', '0', '0', '0', 1),
(496, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C 6HP CH', '1', 'CRANK 6HP CH', 'کرینک  CH R175', NULL, '0', 0, '2026-10-07 08:24:29', '2026-10-07 08:24:29', NULL, '10000496', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(497, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 6HP NTR', '1', 'CRANK 6HP NTR', 'کرینک  NTR R175', NULL, '0', 0, '2026-10-07 08:25:09', '2026-10-07 08:25:09', NULL, '10000497', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(498, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 6HP NTR C', '1', 'CRANK 6HP NTR (COMP)', 'کرینک مکمل NTR R175', NULL, '0', 0, '2026-10-07 08:26:08', '2026-10-07 08:26:08', NULL, '10000498', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(499, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C 8HP CH', '1', 'CRANK 8HP CH', 'کرینک  CH R180', NULL, '0', 0, '2026-10-07 08:26:43', '2026-10-07 08:26:43', NULL, '10000499', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(500, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C 8HP NTR', '1', 'CRANK 8HP NTR', 'کرینک  NTR R180', NULL, '0', 0, '2026-10-07 08:27:33', '2026-10-07 08:27:33', NULL, '10000500', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(501, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C K4100', '1', 'CRANK K4100', 'کرینک  K4100', NULL, '0', 0, '2026-10-07 08:28:13', '2026-10-07 08:28:13', NULL, '10000501', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(502, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C KM138 CG', '1', 'CRANK KM138 CG', 'کرینک  CG KM138', NULL, '0', 0, '2026-10-07 08:28:55', '2026-10-07 08:28:55', NULL, '10000502', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(503, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C KM138 NTR', '1', 'CRANK KM138 NTR', 'کرینک  NTR KM138', NULL, '0', 0, '2026-10-07 08:29:39', '2026-10-07 08:29:39', NULL, '10000503', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(504, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C KM138 NTR C', '1', 'CRANK KM138 NTR (COMP)', 'کرینک مکمل NTR KM138', NULL, '0', 0, '2026-10-07 08:30:49', '2026-10-07 08:30:49', NULL, '10000504', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(505, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'C KM138 NTR D', '1', 'CRANK KM138 NTR DIAMOND', 'کرینک  D NTR KM138', NULL, '0', 0, '2026-10-07 08:32:06', '2026-10-07 08:32:06', NULL, '10000505', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(506, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C KM160 NTR', '1', 'CRANK KM160 NTR', 'کرینک  NTR KM160', NULL, '0', 0, '2026-10-07 08:32:50', '2026-10-07 08:32:50', NULL, '10000506', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(507, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C KM186 NTR', '1', 'CRANK KM186 NTR', 'کرینک  NTR KM186', NULL, '0', 0, '2026-10-07 08:33:30', '2026-10-07 08:33:30', NULL, '10000507', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(508, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C LR4105', '1', 'CRANK LR4105', 'کرینک  LR4105', NULL, '0', 0, '2026-10-07 08:34:15', '2026-10-07 08:34:15', NULL, '10000508', NULL, '0', NULL, '4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(509, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C N180', '1', 'CRANK N180', 'کرینک  N180', NULL, '0', 0, '2026-10-07 08:34:51', '2026-10-07 08:34:51', NULL, '10000509', NULL, '0', NULL, 'N180', '8409-9999', 'Standard', '0', '0', '0', 1),
(510, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C 5HP', '1', 'CRANK R175-II', 'کرینک  R175-II', NULL, '0', 0, '2026-10-07 08:35:55', '2026-10-07 08:35:55', NULL, '10000510', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(511, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C SD1120 CG', '1', 'CRANK SD1120 CG', 'کرینک  CG SD1120', NULL, '0', 0, '2026-10-07 08:36:34', '2026-10-07 08:36:34', NULL, '10000511', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(512, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C SD1120 CH', '1', 'CRANK SD1120 CH', 'کرینک  CH SD1120', NULL, '0', 0, '2026-10-07 08:37:12', '2026-10-07 08:37:12', NULL, '10000512', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(513, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C SD1120 NTR', '1', 'CRANK SD1120 NTR', 'کرینک  NTR SD1120', NULL, '0', 0, '2026-10-07 08:37:57', '2026-10-07 08:37:57', NULL, '10000513', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(514, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C SD1125 CG', '1', 'CRANK SD1125 CG', 'کرینک  CG SD1125', NULL, '0', 0, '2026-10-07 08:38:38', '2026-10-07 08:38:38', NULL, '10000514', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(515, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'C SD1125 CH', '1', 'CRANK SD1125 CH', 'کرینک  CH SD1125', NULL, '0', 0, '2026-10-07 08:39:13', '2026-10-07 08:39:13', NULL, '10000515', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(516, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'C SD1125 NTR', '1', 'CRANK SD1125 NTR', 'کرینک  NTR SD1125', NULL, '0', 0, '2026-10-07 08:39:48', '2026-10-07 08:39:48', NULL, '10000516', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(517, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C WEIGHT 25', '1', 'CRANK WEIGHT 25', 'کرینک ویٹ  25HP', NULL, '0', 0, '2026-10-07 08:40:55', '2026-10-07 08:40:55', NULL, '10000517', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(518, 4, '10', '1', NULL, 33, 1, 1, 'profile_only', 'C YTR4108', '1', 'CRAN YTR4108', 'کرینک  YTR4108', NULL, '0', 0, '2026-10-07 08:42:16', '2026-10-07 08:42:16', NULL, '10000518', NULL, '0', NULL, 'YTR4108', '8409-9999', 'Standard', '0', '0', '0', 1),
(519, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'CG LD ZH', '1', 'CRANK GEAR LD ZH', 'کرینک گراری  ZH LD', NULL, '0', 0, '2026-10-07 08:43:39', '2026-10-07 08:43:39', NULL, '10000519', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(520, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'CG ST ZH', '1', 'CRANK GEAR ST ZH', 'کرینک گراری ZH ST', NULL, '0', 0, '2026-10-07 08:44:41', '2026-10-07 08:44:41', NULL, '10000520', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(521, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CN DT', '1', 'CRANK NUT DT', 'کرینک نٹ DT', NULL, '0', 0, '2026-10-07 08:45:40', '2026-10-07 08:45:40', NULL, '10000521', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(522, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CN ST', '1', 'CRANK NUT ST', 'کرینک نٹ ST', NULL, '0', 0, '2026-10-07 08:46:13', '2026-10-07 08:46:13', NULL, '10000522', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(523, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'C 20HP CG FW', '1', 'CRANK 20HP CG (FIX WEIGHT)', 'کرینک فکس ویٹ CG 20HP', NULL, '0', 0, '2026-10-07 08:47:42', '2026-10-07 08:47:42', NULL, '10000523', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(524, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'CG 12DT FT B', '1', 'CRANK GEAR 12DT FT B', 'کرینک گراری FT DT', NULL, '0', 0, '2026-10-07 08:51:30', '2026-10-07 08:51:30', NULL, '10000524', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(525, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'CG 6HP FT', '1', 'CRANK GEAR 6HP', 'کرینک گراری  6HP', NULL, '0', 0, '2026-10-07 08:52:40', '2026-10-07 08:52:40', NULL, '10000525', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(526, 4, '10', '1', NULL, 12, 1, 1, 'profile_only', 'CG KM186', '1', 'CRANK GEAR KM186', 'کرینک گراری KM186', NULL, '0', 0, '2026-10-07 08:54:22', '2026-10-07 08:54:22', NULL, '10000526', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(527, 4, '10', '1', '3', 14, 1, 0, 'profile_only', 'CG 18LD FT B', '2', 'CRANK GEAR 18LD FT', 'کرینک گراری بلیک FT 18LD', NULL, '0', 0, '2026-10-07 08:55:19', '2026-10-07 08:57:35', NULL, '10000527', '0', '0', NULL, '18LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(528, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'CG ST FT B', '1', 'CRANK GEAR ST FT (BLACK)', 'کرینک گراری بلیک FT ST', NULL, '0', 0, '2026-10-07 08:56:57', '2026-10-07 08:56:57', NULL, '10000528', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(529, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CC KM186', '1', 'CRANK CARTER KM186', 'کرینک کارٹر  KM186', NULL, '0', 0, '2026-10-07 08:59:17', '2026-10-07 08:59:17', NULL, '10000529', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(530, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C LOCK ST', '1', 'CRANK LOCK ST', 'کرینک لاک  ST', NULL, '0', 0, '2026-10-07 09:00:34', '2026-10-07 09:00:34', NULL, '10000530', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(531, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CN 6HP', '1', 'CRANK NUT 6HP', 'کرینک نٹ  R175', NULL, '0', 0, '2026-10-07 09:01:46', '2026-10-07 09:01:46', NULL, '10000531', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(532, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CN KM186', '1', 'CRANK NUT KM186', 'کرینک نٹ  KM186', NULL, '0', 0, '2026-10-07 09:02:32', '2026-10-07 09:02:32', NULL, '10000532', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(533, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C WEIGHT 10HP', '1', 'CRANK WEIGHT 10HP', 'کرینک ویٹ  10HP', NULL, '0', 0, '2026-10-07 09:05:03', '2026-10-07 09:05:03', NULL, '10000533', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(534, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C WEIGHT 16HP', '1', 'CRANK WEIGHT 16HP', 'کرینک ویٹ  16HP', NULL, '0', 0, '2026-10-07 09:05:43', '2026-10-07 09:05:43', NULL, '10000534', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(535, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C WEIGHT 4HP', '1', 'CRANK WEIGHT 4HP', 'کرینک ویٹ  4HP', NULL, '0', 0, '2026-10-07 09:06:34', '2026-10-07 09:06:34', NULL, '10000535', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(536, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'C WEIGHT 6HP', '1', 'CRANK WEIGHT 6HP', 'کرینک ویٹ  R175', NULL, '0', 0, '2026-10-07 09:07:17', '2026-10-07 09:07:17', NULL, '10000536', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(537, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL 10HP CH', '1', 'CYLINDER LINER 10HP CH', 'سیلو  CH 10HP', NULL, '0', 0, '2026-10-07 09:08:55', '2026-10-07 09:08:55', NULL, '10000537', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(538, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 10HP NTR D', '1', 'CYLINDER LINER 10HP NTR (DIAMOND)', 'سیلو  D NTR 10HP', NULL, '0', 0, '2026-10-07 09:12:17', '2026-10-07 09:12:17', NULL, '10000538', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(539, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CYL 10HP NTR GL', '1', 'CYLINDER LINER 10HP NTR (GOLDEN LAZER)', 'سیلو گولڈن لیزر D NTR 10HP', NULL, '0', 0, '2026-10-07 09:13:56', '2026-10-07 09:13:56', NULL, '10000539', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(540, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CYL 10HP NTR BL', '1', 'CYLINDER LINER 10HP NTR (BLACK LAZER)', 'سیلو بلیک لیزر D NTR 10HP', NULL, '0', 0, '2026-10-07 09:14:56', '2026-10-07 09:14:56', NULL, '10000540', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(541, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DW KM160', '1', 'DAMBER WEIGHT KM160', 'ڈمر ویٹ KM160', NULL, '0', 0, '2026-10-08 08:18:02', '2026-10-08 08:18:02', NULL, '10000541', NULL, '0', NULL, 'KM160', '8541-4300', 'Standard', '0', '0', '0', 1),
(542, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DW KM186', '1', 'DAMBER WEIGHT KM186', 'ڈمر ویٹ KM186', NULL, '0', 0, '2026-10-08 08:23:15', '2026-10-08 08:23:15', NULL, '10000542', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(543, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DWP KM160', '1', 'DAMBER WEIGHT PLATE KM160', 'ڈمر ویٹ پلیٹ KM160', NULL, '0', 0, '2026-10-08 08:24:56', '2026-10-08 08:24:56', NULL, '10000543', NULL, '0', NULL, 'KM160', '8541-4300', 'Standard', '0', '0', '0', 1),
(544, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DWP LD', '1', 'DAMBER WEIGHT PLATE LD (CHADAR)', 'ڈمر ویٹ پلیٹ LD (چادر)', NULL, '0', 0, '2026-10-08 08:27:08', '2026-10-08 08:27:08', NULL, '10000544', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(545, 4, '10', '1', '3', 21, 1, 0, 'profile_only', 'DWP S', '1', 'DAMBER WEIGHT PLATE LD', 'ڈمبر ویٹ پلیٹ LD', NULL, '0', 0, '2026-10-08 08:28:44', '2026-10-10 08:23:39', NULL, '10000545', '0', '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(546, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'GOV ST DZ L', '1', 'GOVERNER ST DZ LOCAL', 'گورنر لوکل ST DZ', NULL, '0', 0, '2026-10-08 08:31:05', '2026-10-08 08:31:05', NULL, '10000546', NULL, '0', NULL, 'DZ', '8541-4300', 'Standard', '0', '0', '0', 1),
(547, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WB K4100', '1', 'WATER BODY K4100', 'واٹر باڈی K4100', NULL, '0', 0, '2026-10-08 08:32:30', '2026-10-08 08:32:30', NULL, '10000547', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(548, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WB LR4105', '1', 'WATER BODY K4105', 'واٹر باڈی K4105', NULL, '0', 0, '2026-10-08 08:34:13', '2026-10-08 08:34:13', NULL, '10000548', NULL, '0', NULL, '4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(549, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WBC 495', '1', 'WATER BODY CUPPA 495A', 'واٹر باڈی کپہ 495A', NULL, '0', 0, '2026-10-08 08:35:33', '2026-10-08 08:35:33', NULL, '10000549', NULL, '0', NULL, '495A', '8541-4300', 'Standard', '0', '0', '0', 1),
(550, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WBC DT', '1', 'WATER BODY CUPPA DT', 'واٹر باڈی کپہ DT', NULL, '0', 0, '2026-10-08 08:38:12', '2026-10-08 08:38:12', NULL, '10000550', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(551, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WBC LD', '1', 'WATER BODY CUPPA LD', 'واٹر باڈی کپہ LD', NULL, '0', 0, '2026-10-08 08:39:43', '2026-10-08 08:39:43', NULL, '10000551', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(552, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WBC ST', '1', 'WATER BODY CUPPA ST', 'واٹر باڈی کپہ ST', NULL, '0', 0, '2026-10-08 08:41:19', '2026-10-08 08:41:19', NULL, '10000552', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(553, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WBS ST UP', '1', 'WATER BODY SEAL ST UP', 'واٹر باڈی سیل ST UP', NULL, '0', 0, '2026-10-08 08:42:30', '2026-10-08 08:42:30', NULL, '10000553', NULL, '0', NULL, 'UP', '8541-4300', 'Standard', '0', '0', '0', 1),
(554, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WBT 16HP', '1', 'WATER BODY TOOTI 16HP', 'واٹر باڈی ٹوٹی 16HP', NULL, '0', 0, '2026-10-08 08:43:36', '2026-10-08 08:43:36', NULL, '10000554', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(555, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WP LD', '1', 'WATER PLATE LD', 'واٹر پلیٹ LD', NULL, '0', 0, '2026-10-08 08:45:01', '2026-10-08 08:45:01', NULL, '10000555', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(556, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WT 6HP', '1', 'WATER TENKI 6HP', 'واٹر ٹینکی R175', NULL, '0', 0, '2026-10-08 08:46:14', '2026-10-08 08:46:14', NULL, '10000556', NULL, '0', NULL, 'R175', '8541-4300', 'Standard', '0', '0', '0', 1),
(557, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'WT 8HP', '1', 'WATER TENKI R180', 'واٹر ٹینکی R180', NULL, '0', 0, '2026-10-08 08:47:33', '2026-10-08 08:47:33', NULL, '10000557', NULL, '0', NULL, 'R180', '8541-4300', 'Standard', '0', '0', '0', 1),
(558, 4, '9', '1', NULL, 26, 1, 1, 'profile_only', 'DELIVER VALVE 12DT JSD', '1', 'DELIVER VALVE 12DT JSD', 'ڈلیوری وال JSD 12DT', NULL, '0', 0, '2026-10-08 08:53:14', '2026-10-08 08:53:14', NULL, '10000558', NULL, '0', NULL, 'JSD', '8541-4300', 'Standard', '0', '0', '0', 1),
(559, 4, '9', '1', NULL, 26, 1, 1, 'profile_only', 'DELIVER VALVE 12HP JS', '1', 'DELIVER VALVE 12HP JS', 'ڈلیوری وال JS 12HP', NULL, '0', 0, '2026-10-08 08:54:31', '2026-10-08 08:54:31', NULL, '10000559', NULL, '0', NULL, 'JS', '8541-4300', 'Standard', '0', '0', '0', 1),
(560, 4, '9', '1', NULL, 34, 1, 1, 'profile_only', 'DELIVER VALVE 12HP JSD', '1', 'DELIVER VALVE 12HP JSD', 'ڈلیوری وال JSD 12HP', NULL, '0', 0, '2026-10-08 08:55:49', '2026-10-08 08:55:49', NULL, '10000560', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(561, 4, '9', '1', NULL, 26, 1, 1, 'profile_only', 'DELIVERY VALVE 18HP JS', '1', 'DELIVERY VALVE 18HP JS', 'ڈلیوری وال JS 18HP', NULL, '0', 0, '2026-10-08 08:57:13', '2026-10-08 08:57:13', NULL, '10000561', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(562, 4, '9', '1', NULL, 34, 1, 1, 'profile_only', 'DELIVERY VALVE 18HP JSD', '1', 'DELIVERY VALVE 18HP JSD', 'ڈلیوری وال JSD 18HP', NULL, '0', 0, '2026-10-08 08:58:55', '2026-10-08 08:58:55', NULL, '10000562', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(563, 4, '9', '1', NULL, 26, 1, 1, 'profile_only', 'DELIVERY VALVE STP JS', '1', 'DELIVERY VALVE STP JS', 'ڈلیوری وال JS STP', NULL, '0', 0, '2026-10-08 09:00:15', '2026-10-08 09:00:15', NULL, '10000563', NULL, '0', NULL, 'STP', '8541-4300', 'Standard', '0', '0', '0', 1),
(564, 4, '9', '1', NULL, 34, 1, 1, 'profile_only', 'DELIVERY VALVE STP JSD', '1', 'DELIVERY VALVE STP JSD', 'ڈلیوری وال JSD STP', NULL, '0', 0, '2026-10-08 09:02:24', '2026-10-08 09:02:24', NULL, '10000564', NULL, '0', NULL, 'STP', '8541-4300', 'Standard', '0', '0', '0', 1),
(565, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'DV 12DT IJ', '1', 'DELIVERY VALVE 12DT IJ', 'ڈلیوری وال IJ 12DT', NULL, '0', 0, '2026-10-08 09:03:56', '2026-10-08 09:03:56', NULL, '10000565', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(566, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'DV 12DT IJ F', '1', 'DELIVERY VALVE 12DT IJ F', 'ڈلیوری وال F IJ 12DT', NULL, '0', 0, '2026-10-08 09:05:41', '2026-10-08 09:05:41', NULL, '10000566', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(567, 4, '9', '1', NULL, 15, 1, 1, 'profile_only', 'DV 12DT LFN', '1', 'DELIVERY VALVE 12DT LFN', 'ڈلیوری وال LFN 12DT', NULL, '0', 0, '2026-10-08 09:07:10', '2026-10-08 09:07:10', NULL, '10000567', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(568, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'DV 12DT NTR', '1', 'DELIVERY VALVE 12DT NTR', 'ڈلیوری وال NTR 12DT', NULL, '0', 0, '2026-10-08 09:08:25', '2026-10-08 09:08:25', NULL, '10000568', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(569, 4, '9', '1', NULL, 4, 1, 1, 'profile_only', 'DV 12HP HB', '1', 'DELIVERY VALVE 12HP HB', 'ڈلیوری وال HB 12HP', NULL, '0', 0, '2026-10-08 09:16:50', '2026-10-08 09:16:50', NULL, '10000569', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(570, 4, '9', '1', NULL, 4, 1, 1, 'profile_only', 'DV 12HP HB F', '1', 'DELIVERY VALVE 12HP HB F', 'ڈلیوری وال F HB 12HP', NULL, '0', 0, '2026-10-08 09:18:23', '2026-10-08 09:18:23', NULL, '10000570', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(571, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'DV 12HP IJ F', '1', 'DELIVERY VALVE 12HP IJ F', 'دلیوری وال F IJ 12HP', NULL, '0', 0, '2026-10-08 09:19:26', '2026-10-08 09:19:26', NULL, '10000571', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(572, 4, '9', '1', NULL, 15, 1, 1, 'profile_only', 'DV 12HP LFN', '1', 'DELIVERY VALVE 12HP LFN', 'ڈلیوری وال LFN 12HP', NULL, '0', 0, '2026-10-08 09:20:39', '2026-10-08 09:20:39', NULL, '10000572', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(573, 4, '9', '1', NULL, 2, 1, 1, 'profile_only', 'DV 12HP NTR D', '1', 'DELIVERY VALVE 12HP NTR D', 'ڈلیوری وال NTR D 12HP', NULL, '0', 0, '2026-10-08 09:22:02', '2026-10-08 09:22:02', NULL, '10000573', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(574, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'DV 12HP NTR G', '1', 'DELIVERY VALVE 12HP NTR G', 'ڈلیوری وال  G NTR 12HP', NULL, '0', 0, '2026-10-08 09:25:14', '2026-10-08 09:25:14', NULL, '10000574', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(575, 4, '9', '1', NULL, 4, 1, 1, 'profile_only', 'DV 12HP HB F', '1', 'DELIVERY VALVE 12HP HB F', 'ڈلیوری وال F HB 12HP', NULL, '0', 0, '2026-10-08 09:26:36', '2026-10-08 09:26:36', NULL, '10000575', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1);
INSERT INTO `products` (`id`, `branch_id`, `creater_id`, `category_id`, `sub_category_id`, `brand_id`, `is_part`, `is_assembled`, `completion_status`, `item_code`, `unit_id`, `item_name`, `item_name_urdu`, `color`, `price`, `alert_quantity`, `created_at`, `updated_at`, `deleted_at`, `barcode_path`, `initial_stock`, `wholesale_price`, `image`, `model`, `hs_code`, `pack_type`, `pack_qty`, `piece_per_pack`, `loose_piece`, `type_id`) VALUES
(576, 4, '9', '1', NULL, 4, 1, 1, 'profile_only', 'DV 16HP HB F', '1', 'DELIVERY VALVE 16HP HB F', 'ڈلیوری وال F HB 16HP', NULL, '0', 0, '2026-10-08 09:30:17', '2026-10-08 09:30:17', NULL, '10000576', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(577, 4, '9', '1', NULL, 13, 1, 1, 'profile_only', 'DV 16HP HZ', '1', 'DELIVERY VALVE 16HP HZ', 'ڈلیوری وال HZ 16HP', NULL, '0', 0, '2026-10-08 09:32:08', '2026-10-08 09:32:08', NULL, '10000577', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(578, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'DV 16HP IJ I', '1', 'DELIVERY 16HP IJ I', 'ڈلیوری وال I IJ 16HP', NULL, '0', 0, '2026-10-08 09:37:43', '2026-10-08 09:37:43', NULL, '10000578', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(579, 4, '9', '1', NULL, 15, 1, 1, 'profile_only', 'DV 16HP LFN', '1', 'DELIVERY VALVE 16HP LFN', 'ڈلیوری وال LFN 16HP', NULL, '0', 0, '2026-10-08 09:39:11', '2026-10-08 09:39:11', NULL, '10000579', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(580, 4, '9', '1', NULL, 2, 1, 1, 'profile_only', 'DV 16HP NTR D', '1', 'DELIVERY VALVE 16HP NTR D', 'ڈلیوری وال NTR D 18HP', NULL, '0', 0, '2026-10-08 09:41:48', '2026-10-08 09:41:48', NULL, '10000580', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(581, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'DV 16HP HP NTR G', '1', 'DELIVERY VALVE 16HP NTR G', 'ڈلیوری وال G NTR 16HP', NULL, '0', 0, '2026-10-09 05:52:28', '2026-10-09 05:52:28', NULL, '10000581', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(582, 4, '9', '1', NULL, 4, 1, 1, 'profile_only', 'DV 18HP HB', '1', 'DELIVERY VALVE 18HP HB', 'ڈلیوری وال HB 18HP', NULL, '0', 0, '2026-10-09 05:53:55', '2026-10-09 05:53:55', NULL, '10000582', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(583, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DV 2015A', '1', 'DELIVERY VALVE 2105A (24HP)', 'ڈلیوری وال 21054 (24HP)', NULL, '0', 0, '2026-10-09 05:59:25', '2026-10-09 05:59:25', NULL, '10000583', NULL, '0', NULL, '24HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(584, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DV KM186', '1', 'DELIVERY VALVE KM186', 'ڈلیوری وال KM186', NULL, '0', 0, '2026-10-09 06:01:29', '2026-10-09 06:01:29', NULL, '10000584', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(585, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DV LR4105', '1', 'DELIVERY VALVE LR4105', 'ڈلیوری وال LR4105', NULL, '0', 0, '2026-10-09 06:04:28', '2026-10-09 06:04:28', NULL, '10000585', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(586, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DV LR4105 N', '1', 'DELIVERY VALVE LR4105 NEW', 'ڈلیوری وال LR4105 نیو ماڈل', NULL, '0', 0, '2026-10-09 06:05:41', '2026-10-09 06:05:41', NULL, '10000586', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(587, 4, '9', '1', NULL, 4, 1, 1, 'profile_only', 'DV STP HB', '1', 'DELIVERY VALVE STP HB', 'ڈلیوری وال HB STP', NULL, '0', 0, '2026-10-09 06:06:52', '2026-10-09 06:06:52', NULL, '10000587', NULL, '0', NULL, 'STP', '8541-4300', 'Standard', '0', '0', '0', 1),
(588, 4, '9', '1', NULL, 4, 1, 1, 'profile_only', 'DV STP HB F', '1', 'DELIVERY VALVE STP HB F', 'ڈلیوری وال F HB STP', NULL, '0', 0, '2026-10-09 06:08:06', '2026-10-09 06:08:06', NULL, '10000588', NULL, '0', NULL, 'STP', '8541-4300', 'Standard', '0', '0', '0', 1),
(589, 4, '9', '1', NULL, 13, 1, 1, 'profile_only', 'DV STP ZH', '1', 'DELIVERY VALVE STP ZH', 'ڈلیوری وال ZH STP', NULL, '0', 0, '2026-10-09 06:09:48', '2026-10-09 06:09:48', NULL, '10000589', NULL, '0', NULL, 'STP', '8541-4300', 'Standard', '0', '0', '0', 1),
(590, 4, '9', '1', NULL, 15, 1, 1, 'profile_only', 'DV STP LFN', '1', 'DELIVERY VALVE STP LFN', 'ڈلیوری وال LFN STP', NULL, '0', 0, '2026-10-09 06:15:05', '2026-10-09 06:15:05', NULL, '10000590', NULL, '0', NULL, 'STP', '8541-4300', 'Standard', '0', '0', '0', 1),
(591, 4, '9', '1', NULL, 2, 1, 1, 'profile_only', 'DV STP NTR D', '1', 'DELIVERY VALVE STP NTR (DIAMOND)', 'ڈلیوری وال D NTR STP', NULL, '0', 0, '2026-10-09 06:16:29', '2026-10-09 06:16:29', NULL, '10000591', NULL, '0', NULL, 'STP', '8541-4300', 'Standard', '0', '0', '0', 1),
(592, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'DV STP NTR G', '1', 'DELIVERY VALVE STP NTR G', 'ڈلیوری وال G NTR STP', NULL, '0', 0, '2026-10-09 06:17:34', '2026-10-09 06:17:34', NULL, '10000592', NULL, '0', NULL, 'STP', '8541-4300', 'Standard', '0', '0', '0', 1),
(593, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DV YTR4108', '1', 'DELIVERY VALVE YTR 4108', 'ڈلیوری وال    YTR4108', NULL, '0', 0, '2026-10-09 06:19:20', '2026-10-09 06:19:20', NULL, '10000593', NULL, '0', NULL, 'YTR4108', '8541-4300', 'Standard', '0', '0', '0', 1),
(594, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DVS 12HP', '1', 'DELIVERY VALVE SPRING 12HP', 'ڈلیوری وال سپرنگ 12HP', NULL, '0', 0, '2026-10-09 06:33:41', '2026-10-09 06:33:41', NULL, '10000594', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(595, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DVS 16HP', '1', 'DELIVERY VALVE SPRING 16HP', 'ڈلیوری وال سپرنگ 16HP', NULL, '0', 0, '2026-10-09 06:35:32', '2026-10-09 06:35:32', NULL, '10000595', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(596, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DVW 12DT', '1', 'DELIVERY VALVE WASHER 12DT', 'ڈلیوری وال واشر 12DT', NULL, '0', 0, '2026-10-09 06:37:01', '2026-10-09 06:37:01', NULL, '10000596', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(597, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DVW 16HP', '1', 'DELIVERY VALVE WASHER 16HP', 'ڈلیوری وال واشر 16HP', NULL, '0', 0, '2026-10-09 06:38:09', '2026-10-09 06:38:09', NULL, '10000597', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(598, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DC KM138', '1', 'DIESEL CUPPA KM138', 'ڈیزل کپہ KM138', NULL, '0', 0, '2026-10-09 06:39:19', '2026-10-09 06:39:19', NULL, '10000598', NULL, '0', NULL, 'KM138', '8541-4300', 'Standard', '0', '0', '0', 1),
(599, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DC LD CKD B', '1', 'DIESEL CUPPA 20LD CKD BLUE', 'ڈیزل کپہ CKD 20LD', NULL, '0', 0, '2026-10-09 06:40:59', '2026-10-09 06:40:59', NULL, '10000599', NULL, '0', NULL, '20LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(600, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'DC LD NTR', '1', 'DIESEL CUPPA LD NTR', 'ڈیزل کپہ NTR LD', NULL, '0', 0, '2026-10-09 06:42:05', '2026-10-09 06:42:05', NULL, '10000600', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(601, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'DC ST NTR', '1', 'DIESEL CUPPA ST NTR', 'ڈیزل کپہ NTR ST', NULL, '0', 0, '2026-10-09 06:43:05', '2026-10-09 06:43:05', NULL, '10000601', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(602, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DCF DT', '1', 'DIESEL CUPPA FILTER DT', 'ڈیزل کپہ فلٹر DT', NULL, '0', 0, '2026-10-09 06:53:43', '2026-10-09 06:53:43', NULL, '10000602', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(603, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DCF ST', '1', 'DIESEL CUPPA FILTER ST', 'ڈیزل کپہ فلٹر ST', NULL, '0', 0, '2026-10-09 07:02:04', '2026-10-09 07:02:04', NULL, '10000603', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(604, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'DF 6HP L', '1', 'DIESEL FILTER 6HP LOCAL', 'ڈیزل فلٹر لوکل 6HP', NULL, '0', 0, '2026-10-09 07:04:25', '2026-10-09 07:04:25', NULL, '10000604', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(605, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 10HP', '1', 'DIESEL PIPE 10HP', 'ڈیزل پائپ 10HP', NULL, '0', 0, '2026-10-09 07:06:02', '2026-10-09 07:06:02', NULL, '10000605', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(606, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 12DT', '1', 'DIESEL PIPE 12DT', 'ڈیزل پائپ 12DT', NULL, '0', 0, '2026-10-09 07:19:42', '2026-10-09 07:19:42', NULL, '10000606', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(607, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'D PIPE 16HP L S', '1', 'DIESEL PIPE 16HP LOCAL SHOPER', 'ڈیزل پائپ لوکل شاپر والا 16HP', NULL, '0', 0, '2026-10-09 07:21:36', '2026-10-09 07:21:36', NULL, '10000607', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(608, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 18HP C', '1', 'DIESEL PIPE 18HP COPPER', 'ڈیزل پائپ کاپر 18HP', NULL, '0', 0, '2026-10-09 07:22:53', '2026-10-09 07:22:53', NULL, '10000608', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(609, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 20LD', '1', 'DIESEL PIPE 20LD ON OFF WALA', 'ڈیزل پائپ 20LD آن آف والا', NULL, '0', 0, '2026-10-09 07:25:33', '2026-10-09 07:25:33', NULL, '10000609', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(610, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 20LD A', '1', 'DIESEL PIPE 20LD A', 'ڈیزل پائپ  A 20LD', NULL, '0', 0, '2026-10-09 07:27:20', '2026-10-09 07:27:20', NULL, '10000610', NULL, '0', NULL, '20LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(611, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 20LD S', '1', 'DIESEL PIPE 20LD S', 'ڈیزل پائپ S 20LD', NULL, '0', 0, '2026-10-09 07:30:56', '2026-10-09 07:30:56', NULL, '10000611', NULL, '0', NULL, '20LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(612, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 6HP', '1', 'DIESEL PIPE 6HP', 'ڈیزل پائپ 6HP', NULL, '0', 0, '2026-10-09 07:33:12', '2026-10-09 07:33:12', NULL, '10000612', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(613, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 8HP', '1', 'DIESEL PIPE 8HP', 'ڈیزل پائپ 8HP', NULL, '0', 0, '2026-10-09 07:34:35', '2026-10-09 07:34:35', NULL, '10000613', NULL, '0', NULL, '8HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(614, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE KM148 RED', '1', 'DIESEL PIPE KM148 RED', 'ڈیزل پائپ KM148 لال', NULL, '0', 0, '2026-10-10 03:04:35', '2026-10-10 03:04:35', NULL, '10000614', NULL, '0', NULL, 'KM148', '8541-4300', 'Standard', '0', '0', '0', 1),
(615, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE ST P', '1', 'DIESEL PIPE ST PLASTIC', 'ڈیزل پائپ 20HP پلاسٹک', NULL, '0', 0, '2026-10-10 03:06:24', '2026-10-10 03:06:24', NULL, '10000615', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(616, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'S PIPE ST', '1', 'DIESEL PIPE ST S', 'S پائپ ST', NULL, '0', 0, '2026-10-10 03:08:34', '2026-10-10 03:08:34', NULL, '10000616', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(617, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'U PIPE ST', '1', 'DIESEL PIPE ST U', 'ڈیزل پائپ U ST', NULL, '0', 0, '2026-10-10 03:10:17', '2026-10-10 03:10:17', NULL, '10000617', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(618, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'U PIPE ST P', '1', 'U PIPE ST PLASTIC', 'U پائپ ST پلاسٹک', NULL, '0', 0, '2026-10-10 03:11:33', '2026-10-10 03:11:33', NULL, '10000618', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(619, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DPP 12HP', '1', 'DIESEL PUMP PLUG 12HP', 'ڈیزل پمپ پلگ 12HP', NULL, '0', 0, '2026-10-10 03:20:16', '2026-10-10 03:20:16', NULL, '10000619', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(620, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DPP 4HP', '1', 'DIESEL PUMP PLUG 4HP', 'ڈیزل پمپ پلگ 4HP', NULL, '0', 0, '2026-10-10 03:21:15', '2026-10-10 03:21:15', NULL, '10000620', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(621, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DPP DT', '1', 'DIESEL PUMP PLUG DT', 'ڈیزل پمپ پلگ DT', NULL, '0', 0, '2026-10-10 03:22:21', '2026-10-10 03:22:21', NULL, '10000621', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(622, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DPP KM186', '1', 'DIESEL PUMP PLUG KM186', 'ڈیزل پمپ پلگ KM186', NULL, '0', 0, '2026-10-10 03:23:22', '2026-10-10 03:23:22', NULL, '10000622', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(623, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DPP STP', '1', 'DIESEL PUMP PLUG STP', 'ڈیزل پمپ پلگ STP', NULL, '0', 0, '2026-10-10 03:24:33', '2026-10-10 03:24:33', NULL, '10000623', NULL, '0', NULL, 'STP', '8541-4300', 'Standard', '0', '0', '0', 1),
(624, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DT 10HP', '1', 'DIESEL TENKI EM185', 'ڈیزل ٹینکی 10HP', NULL, '0', 0, '2026-10-10 03:28:12', '2026-10-10 03:28:12', NULL, '10000624', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(625, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DT 12DT F', '1', 'DIESEL TENKI 12DT F', 'ڈیزل ٹینکی 12DT (فائبر)', NULL, '0', 0, '2026-10-10 03:29:54', '2026-10-10 03:29:54', NULL, '10000625', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(626, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DT 12DT I', '1', 'DIESEL TENKI 12DT IRON', 'ڈیزل ٹینکی لوہا 12DT', NULL, '0', 0, '2026-10-10 03:36:59', '2026-10-10 03:36:59', NULL, '10000626', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(627, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DT 6HP', '1', 'DIESEL TENKI 6HP', 'ڈیزل ٹینکی 6HP', NULL, '0', 0, '2026-10-10 03:38:20', '2026-10-10 03:38:20', NULL, '10000627', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(628, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DT K4100', '1', 'DIESEL TENKI K4100', 'ڈیزل ٹینکی K4100', NULL, '0', 0, '2026-10-10 03:40:29', '2026-10-10 03:40:29', NULL, '10000628', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(629, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DT ZH1125', '1', 'DIESEL TENKI ZH1125', 'ڈیزل ٹینکی ZH1125', NULL, '0', 0, '2026-10-10 03:41:29', '2026-10-10 03:41:29', NULL, '10000629', NULL, '0', NULL, 'ZH1125', '8541-4300', 'Standard', '0', '0', '0', 1),
(630, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DT ZS1125', '1', 'DIESEL TENKI ZS1125', 'ڈیزل ٹینکی ZS1125', NULL, '0', 0, '2026-10-10 03:42:31', '2026-10-10 03:42:31', NULL, '10000630', NULL, '0', NULL, 'ZS1125', '8541-4300', 'Standard', '0', '0', '0', 1),
(631, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DT CHINA', '1', 'DIESEL TEE CHINA', 'ڈیزل T چائنہ', NULL, '0', 0, '2026-10-10 03:44:06', '2026-10-10 03:44:06', NULL, '10000631', NULL, '0', NULL, 'T', '8541-4300', 'Standard', '0', '0', '0', 1),
(632, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DTW 10MM', '1', 'DIESEL TEE WASHER 10MM', 'ڈیزل ٹی واشر 10MM', NULL, '0', 0, '2026-10-10 03:45:37', '2026-10-10 03:45:37', NULL, '10000632', NULL, '0', NULL, '10MM', '8541-4300', 'Standard', '0', '0', '0', 1),
(633, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DTW 12MM', '1', 'DIESEL TEE WASHER 12MM', 'ڈیزل ٹی واشر 12MM', NULL, '0', 0, '2026-10-10 03:46:59', '2026-10-10 03:46:59', NULL, '10000633', NULL, '0', NULL, '12MM', '8541-4300', 'Standard', '0', '0', '0', 1),
(634, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DTW 14MM', '1', 'DIESEL TEE WASHER 14MM', 'ڈیزل ٹی واشر 14MM', NULL, '0', 0, '2026-10-10 03:48:00', '2026-10-10 03:48:00', NULL, '10000634', NULL, '0', NULL, '14MM', '8541-4300', 'Standard', '0', '0', '0', 1),
(635, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DTW 16MM', '1', 'DIESEL TEE WASHER 16MM', 'ڈیزل ٹی واشر 16MM', NULL, '0', 0, '2026-10-10 03:49:13', '2026-10-10 03:49:13', NULL, '10000635', NULL, '0', NULL, '16MM', '8541-4300', 'Standard', '0', '0', '0', 1),
(636, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DTW 20MM', '1', 'DIESEL TEE WASHER 20MM', 'ڈیزل ٹی واشر 20MM', NULL, '0', 0, '2026-10-10 03:51:29', '2026-10-10 03:51:29', NULL, '10000636', NULL, '0', NULL, '20MM', '8541-4300', 'Standard', '0', '0', '0', 1),
(637, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'DTW 24MM', '1', 'DIESEL TEE WASHER 24MM', 'ڈیزل ٹی واشر 24MM', NULL, '0', 0, '2026-10-10 03:52:43', '2026-10-10 03:52:43', NULL, '10000637', NULL, '0', NULL, '24MM', '8541-4300', 'Standard', '0', '0', '0', 1),
(638, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OTW 10MM', '1', 'OIL TEE WASHER 10MM', 'آئل ٹی واشر 10MM', NULL, '0', 0, '2026-10-10 03:53:55', '2026-10-10 03:53:55', NULL, '10000638', NULL, '0', NULL, '10MM', '8541-4300', 'Standard', '0', '0', '0', 1),
(639, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 20HP C', '1', 'DIESEL PIPE 20HP (COPPER)', 'ڈیزل پائپ 20HP (کاپر)', NULL, '0', 0, '2026-10-10 03:55:25', '2026-10-10 03:55:25', NULL, '10000639', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(640, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'D PIPE 6HP S', '1', 'DIESEL PIPE 6HP SMALL', 'ڈیزل پائپ 6HP چھوٹا', NULL, '0', 0, '2026-10-10 03:57:05', '2026-10-10 03:57:05', NULL, '10000640', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(641, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'DT CH', '1', 'DIESEL TEE (DABI WALI)', 'ڈیزل ٹی (ڈبی والی)', NULL, '0', 0, '2026-10-10 03:58:44', '2026-10-10 03:58:44', NULL, '10000641', NULL, '0', NULL, 'DIESEL TEE', '8541-4300', 'Standard', '0', '0', '0', 1),
(642, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 12HP AA L', '1', 'CYLINDER LINER 12 AA (LAZER)', 'سیلو لیزر AA 12HP', NULL, '0', 0, '2026-10-10 04:24:36', '2026-10-10 04:24:36', NULL, '10000642', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(643, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 12HP AA F', '1', 'CYLINDER LINER 12 AA (LAZER F)', 'سیلو لیزر F AA 12HP', NULL, '0', 0, '2026-10-10 04:26:04', '2026-10-10 04:26:04', NULL, '10000643', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 2),
(644, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL 12HP CH', '1', 'CYLINDER LINER 12HP CH', 'سیلو CH 12HP', NULL, '0', 0, '2026-10-10 04:26:54', '2026-10-10 04:26:54', NULL, '10000644', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(645, 4, '10', '1', '3', 2, 1, 0, 'profile_only', 'CYL 12HP NTR', '1', 'CYLINDER LINER 12HP NTR (DIAMOND)', 'سیلو  D NTR 12HP', NULL, '0', 0, '2026-10-10 04:27:53', '2026-10-10 04:31:12', NULL, '10000645', '0', '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(646, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 12HP NTR D BL', '1', 'CYLINDER LINER 12HP NTR  BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR 12HP', NULL, '0', 0, '2026-10-10 04:30:01', '2026-10-10 04:30:01', NULL, '10000646', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(647, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 12HP S', '2', 'CYLINDER LINDER 12HP SUN BRAND', 'سیلو سن برانڈ  12HP', NULL, '0', 0, '2026-10-10 04:36:03', '2026-10-10 04:36:03', NULL, '10000647', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(648, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 16DT NTR D', '1', 'CYLINDER LINER 16DT NTR (DIAMOND)', 'سیلو  D NTR 16DT', NULL, '0', 0, '2026-10-10 04:37:22', '2026-10-10 04:37:22', NULL, '10000648', NULL, '0', NULL, '16DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(649, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 16DT NTR D 8MM', '1', 'CYLINDER LINER 16DT NTR (DIAMOND) 8MM', 'سیلو D NTR 16DT  8MM', NULL, '0', 0, '2026-10-10 04:38:50', '2026-10-10 04:38:50', NULL, '10000649', NULL, '0', NULL, '16DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(650, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 16DT NTR D BL', '1', 'CYLINDER LINER 16DT NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR 16DT', NULL, '0', 0, '2026-10-10 04:40:21', '2026-10-10 04:40:21', NULL, '10000650', NULL, '0', NULL, '16DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(651, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 16DT NTR D GL', '1', 'CYLINDER LINER 16DT GOLDEN (DIAMOND)', 'سیلو گولڈن لیزر  D NTR 16DT', NULL, '0', 0, '2026-10-10 04:42:10', '2026-10-10 04:42:10', NULL, '10000651', NULL, '0', NULL, '16DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(652, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 16HP BB L', '1', 'CYLINDER LINER 16HP BB (LAZER)', 'سیلو لیزر  BB 16HP', NULL, '0', 0, '2026-10-10 04:44:03', '2026-10-10 04:44:03', NULL, '10000652', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(653, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL 16HP CH', '1', 'CYLINDER LINER 16HP CH', 'سیلو  CH 16HP', NULL, '0', 0, '2026-10-10 04:44:41', '2026-10-10 04:44:41', NULL, '10000653', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(654, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 16HP NTR D', '1', 'CYLINDER LINER 16HP NTR (DIAMOND)', 'سیلو  D NTR 16HP', NULL, '0', 0, '2026-10-10 04:46:16', '2026-10-10 04:46:16', NULL, '10000654', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(655, 4, '10', '1', '3', 2, 1, 0, 'profile_only', 'CYL 16HP NTR D BL', '1', 'CYLINDER LINER 16HP NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر D NTR 16HP', NULL, '0', 0, '2026-10-10 04:47:50', '2026-10-10 04:48:23', NULL, '10000655', '0', '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(656, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 16HP NTR D GL', '1', 'CYLINDER LINER 16HP NTR GOLDEN (DIAMOND)', 'سیلو گولڈن لیزر  D NTR 16HP', NULL, '0', 0, '2026-10-10 04:50:58', '2026-10-10 04:50:58', NULL, '10000656', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(657, 4, '10', '1', NULL, 17, 1, 1, 'profile_only', 'CYL 16HP R', '1', 'CYLINDER LINER 16HP RABBIT', 'سیلو خرگو ش  16HP', NULL, '0', 0, '2026-10-10 04:52:28', '2026-10-10 04:52:28', NULL, '10000657', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(658, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 16HP S', '1', 'CYLINDER LINER 16HP SUN BRAND', 'سیلو سن برانڈ  16HP', NULL, '0', 0, '2026-10-10 04:53:26', '2026-10-10 04:53:26', NULL, '10000658', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(659, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 18HP CC L', '1', 'CYLINDER LINER 18HP CC (LAZER)', 'سیلو لیزر  CC 18HP', NULL, '0', 0, '2026-10-10 04:54:58', '2026-10-10 04:54:58', NULL, '10000659', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(660, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL 18HP CH', '1', 'CYLINDER LINER 18HP CH', 'سیلو  CH 18HP', NULL, '0', 0, '2026-10-10 04:55:41', '2026-10-10 04:55:41', NULL, '10000660', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(661, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 18HP NTR D', '1', 'CYLINDER LINER 18HP NTR (DIAMOND)', 'سیلو  D NTR 18HP', NULL, '0', 0, '2026-10-10 04:56:45', '2026-10-10 04:56:45', NULL, '10000661', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(662, 4, '10', '1', '3', 1, 1, 0, 'profile_only', 'CYL 18HP NTR D BL', '1', 'CYLINDER LINER 18HP NTR BLACK', 'سیلو بلیک   NTR 18HP', NULL, '0', 0, '2026-10-10 04:58:00', '2026-10-10 04:59:22', NULL, '10000662', '0', '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(663, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 18HP S', '1', 'CYLINDER LINER 18HP SUN BRAND', 'سیلو سن برانڈ  18HP', NULL, '0', 0, '2026-10-10 05:00:25', '2026-10-10 05:00:25', NULL, '10000663', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(664, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL 20HP CH', '1', 'CYLINDER LINER 20HP CH', 'سیلو  CH 20HP', NULL, '0', 0, '2026-10-10 05:01:24', '2026-10-10 05:01:24', NULL, '10000664', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(665, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 20HP DD L', '1', 'CYLINDER LINER 20HP DD (LAZER)', 'سیلو لیزر  DD 20HP', NULL, '0', 0, '2026-10-10 05:02:23', '2026-10-10 05:02:23', NULL, '10000665', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(666, 4, '10', '1', NULL, 18, 1, 1, 'profile_only', 'CYL 18HP XT', '1', 'CYLINDER LINER 18HP XT', 'سیلو  XT 18HP', NULL, '0', 0, '2026-10-10 05:03:43', '2026-10-10 05:03:43', NULL, '10000666', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(667, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 20HP NTR D', '1', 'CYLINDER LINER 20HP NTR (DIAMOND)', 'سیلو  D NTR 20HP', NULL, '0', 0, '2026-10-10 05:04:44', '2026-10-10 05:04:44', NULL, '10000667', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(668, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 20HP NTR D BL', '1', 'CYLINDER LINER 20HP NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR 20HP', NULL, '0', 0, '2026-10-10 05:07:23', '2026-10-10 05:07:23', NULL, '10000668', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(669, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 20HP NTR D GL', '1', 'CYLINDER LINER 20HP NTR GOLDEN (DIAMOND)', 'سیلو گولڈن لیزر  D NTR 20HP', NULL, '0', 0, '2026-10-10 05:08:57', '2026-10-10 05:08:57', NULL, '10000669', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(670, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 20HP S', '1', 'CYLINDER LINER 20HP SUN BRAND', 'سیلو سن برانڈ  20HP', NULL, '0', 0, '2026-10-10 05:10:26', '2026-10-10 05:10:26', NULL, '10000670', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(671, 4, '10', '1', NULL, 18, 1, 1, 'profile_only', 'CYL 20HP XT', '1', 'CYLINDER LINER 20HP XT', 'سیلو  XT 20HP', NULL, '0', 0, '2026-10-10 05:11:21', '2026-10-10 05:11:21', NULL, '10000671', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(672, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CYL 2100 NTR', '1', 'CYLINDER LINER 2100 NTR', 'سیلو  NTR 2100', NULL, '0', 0, '2026-10-10 05:12:12', '2026-10-10 05:12:12', NULL, '10000672', NULL, '0', NULL, '2100', '8409-9999', 'Standard', '0', '0', '0', 1),
(673, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CYL 22HP', '1', 'CYLINDER LINER 22HP', 'سیلو  22HP', NULL, '0', 0, '2026-10-10 05:13:02', '2026-10-10 05:13:02', NULL, '10000673', NULL, '0', NULL, '22HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(674, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CYL 24HP', '1', 'CYLINDER LINER 24HP', 'سیلو  24HP', NULL, '0', 0, '2026-10-10 05:13:56', '2026-10-10 05:13:56', NULL, '10000674', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(675, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL 25HP CH', '1', 'CYLINDER LINER 25HP CH', 'سیلو  CH 25HP', NULL, '0', 0, '2026-10-10 05:14:50', '2026-10-10 05:14:50', NULL, '10000675', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(676, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 25HP EE L', '1', 'CYLINDER LINER 25HP EE (LAZER)', 'سیلو لیزر  EE 25HP', NULL, '0', 0, '2026-10-10 05:15:48', '2026-10-10 05:15:48', NULL, '10000676', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(677, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 25HP NTR D', '1', 'CYLINDER LINER 25HP NTR (DIAMOND)', 'سیلو  D NTR 25HP', NULL, '0', 0, '2026-10-10 05:16:50', '2026-10-10 05:16:50', NULL, '10000677', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(678, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 25HP NTR D BL', '1', 'CYLINDER LINER NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر D NTR 25HP', NULL, '0', 0, '2026-10-10 05:17:57', '2026-10-10 05:17:57', NULL, '10000678', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(679, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 25HP NTR D GL', '1', 'CYLINDER LINER 25HP NTR GOLDEN (DIAMOND)', 'سیلو گو لڈن لیزر  D NTR 25HP', NULL, '0', 0, '2026-10-10 05:19:10', '2026-10-10 05:19:10', NULL, '10000679', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(680, 4, '10', '1', NULL, 17, 1, 1, 'profile_only', 'CYL 25HP R', '1', 'CYLINDER LINER 25HP RABBIT', 'سیلو خرگوش 25HP', NULL, '0', 0, '2026-10-10 05:20:17', '2026-10-10 05:20:17', NULL, '10000680', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(681, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 25HP S', '1', 'CYLINDER LINER 25 SUN BRAND', 'سیلو سن برانڈ  25HP', NULL, '0', 0, '2026-10-10 05:23:47', '2026-10-10 05:23:47', NULL, '10000681', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(682, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 25HP S F', '1', 'CYLINDER LINER 25 SUN BRAND F', 'سیلو سن برانڈ F  25HP', NULL, '0', 0, '2026-10-10 05:24:46', '2026-10-10 05:24:46', NULL, '10000682', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(683, 4, '10', '1', NULL, 18, 1, 1, 'profile_only', 'CYL 25HP XT', '1', 'CYLINDER LINER 25HP XT', 'سیلو  XT 25HP', NULL, '0', 0, '2026-10-10 05:25:41', '2026-10-10 05:25:41', NULL, '10000683', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(684, 4, '10', '1', NULL, 18, 1, 1, 'profile_only', 'CYL 25HP XT W', '1', 'CYLINDER LINER 25HP XT (WHITE)', 'سیلو سفید XT 25HP', NULL, '0', 0, '2026-10-10 05:27:02', '2026-10-10 05:27:02', NULL, '10000684', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(685, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL 25LD CH', '1', 'CYLINDER LINER 25LD CH', 'سیلو  CH 25LD', NULL, '0', 0, '2026-10-10 05:27:48', '2026-10-10 05:27:48', NULL, '10000685', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(686, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 25LD FF L', '1', 'CYLINDER LINER 25LD FF (LAZER)', 'سیلو لیزر  FF 25LD', NULL, '0', 0, '2026-10-10 05:28:47', '2026-10-10 05:28:47', NULL, '10000686', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(687, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 25LD NTR D', '1', 'CYLINDER LINER 25LD NTR (DIAMOND)', 'سیلو  D NTR 25LD', NULL, '0', 0, '2026-10-10 05:31:49', '2026-10-10 05:31:49', NULL, '10000687', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(688, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL 25LD NTR D BL', '2', 'CYLINDER LINER 25LD NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR 25LD', NULL, '0', 0, '2026-10-10 05:33:37', '2026-10-10 05:33:37', NULL, '10000688', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(689, 4, '10', '1', NULL, 17, 1, 1, 'profile_only', 'CYL 25LD R', '1', 'CYLINDER LINER 25LD RABBIT', 'سیلو خرگوش 25LD', NULL, '0', 0, '2026-10-10 05:35:28', '2026-10-10 05:35:28', NULL, '10000689', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(690, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL 25LD S', '2', 'CYLINDER LINER 25LD SUN BRAND', 'سیلو سن برانڈ  25LD', NULL, '0', 0, '2026-10-10 05:36:31', '2026-10-10 05:36:31', NULL, '10000690', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(691, 4, '10', '1', NULL, 18, 1, 1, 'profile_only', 'CYL 25LD XT', '1', 'CYLINDER LINER 25LD XT', 'سیلو  XT 25LD', NULL, '0', 0, '2026-10-10 05:37:32', '2026-10-10 05:37:32', NULL, '10000691', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(692, 4, '10', '1', NULL, 33, 1, 1, 'profile_only', 'CYL YTR4105', '1', 'CYLINDER LINER YTR4105', 'سیلو  YTR4105', NULL, '0', 0, '2026-10-10 05:39:42', '2026-10-10 05:39:42', NULL, '10000692', NULL, '0', NULL, 'YTR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(693, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CYL 6110', '1', 'CYLINDER LINER 6110', 'سیلو 6110', NULL, '0', 0, '2026-10-10 05:41:24', '2026-10-10 05:41:24', NULL, '10000693', NULL, '0', NULL, '6110', '8409-9999', 'Standard', '0', '0', '0', 1),
(694, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CYL 5HP NTR', '1', 'CYLINDER LINER R175-II NTR', 'سیلو  NTR R175-II', NULL, '0', 0, '2026-10-10 05:42:43', '2026-10-10 05:42:43', NULL, '10000694', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(695, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CYL 7HP', '1', 'CYLINDER LINER 7HP CHINA', 'سیلو چائینہ 7HP', NULL, '0', 0, '2026-10-10 05:43:51', '2026-10-10 05:43:51', NULL, '10000695', NULL, '0', NULL, '7HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(696, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CYL 9HP NTR BL', '1', 'CYLINDER LINER 9HP NTR BLACK', 'سیلو بلیک لیزر  NTR 9HP', NULL, '0', 0, '2026-10-10 05:45:16', '2026-10-10 05:45:16', NULL, '10000696', NULL, '0', NULL, '9HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(697, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CYL K4100 KH', '1', 'CYLINDER LINER K4100 KHAKI PACKING', 'سیلو خاکی پیکنگ  K4100', NULL, '0', 0, '2026-10-10 05:47:01', '2026-10-10 05:47:01', NULL, '10000697', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(698, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL K4100 NTR D', '1', 'CYLINDER LINER K4100 NTR (DIAMOND)', 'سیلو  D NTR K4100', NULL, '0', 0, '2026-10-10 05:48:04', '2026-10-10 05:48:04', NULL, '10000698', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(699, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL K4100 NTR BL', '1', 'CYLINDER LINER K4100 NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR K4100', NULL, '0', 0, '2026-10-10 05:49:12', '2026-10-10 05:49:12', NULL, '10000699', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(700, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'CYL K4100 NTR GL', '1', 'CYLINDER LINER K4100 NTR GOLDEN LAZER', 'سیلو گولڈن لیزر  NTR KM4100', NULL, '0', 0, '2026-10-10 05:51:43', '2026-10-10 05:51:43', NULL, '10000700', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(701, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM130 NTR D', '1', 'CYLINDER LINER KM130 NTR D', 'سیلو  D NTR KM130', NULL, '0', 0, '2026-10-10 05:53:27', '2026-10-10 05:53:27', NULL, '10000701', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(702, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM130 NTR D BL', '1', 'CYLINDER LINER KM130 NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR KM130', NULL, '0', 0, '2026-10-10 05:54:37', '2026-10-10 05:54:37', NULL, '10000702', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(703, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL KM138 CH', '1', 'CYLINDER LINER KM138 CH', 'سیلو  CH KM138', NULL, '0', 0, '2026-10-10 05:55:49', '2026-10-10 05:55:49', NULL, '10000703', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(704, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM138 NTR D', '1', 'CYLINDER LINER KM138 NTR (DIAMOND)', 'سیلو  D NTR KM138', NULL, '0', 0, '2026-10-10 05:56:48', '2026-10-10 05:56:48', NULL, '10000704', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(705, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM138 NTR D BL', '1', 'CYLINDER LINER KM138 NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR KM138', NULL, '0', 0, '2026-10-10 05:57:57', '2026-10-10 05:57:57', NULL, '10000705', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(706, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL KM138 S', '1', 'CYLINDER LINER KM138 SUN BRAND', 'سیلو سن برانڈ  KM138', NULL, '0', 0, '2026-10-10 05:59:23', '2026-10-10 05:59:23', NULL, '10000706', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(707, 4, '10', '1', '3', 5, 1, 0, 'profile_only', 'CYL KM148 CH', '1', 'CYLINDER KM148 CH', 'سیلو  CH KM148', NULL, '0', 0, '2026-10-10 06:00:27', '2026-10-10 06:00:58', NULL, '10000707', '0', '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(708, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM148 NTR D', '1', 'CYLINDER LINER KM148 NTR (DIAMOND)', 'سیلو  D NTR KM148', NULL, '0', 0, '2026-10-10 06:02:01', '2026-10-10 06:02:01', NULL, '10000708', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(709, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM148 NTR D BL', '1', 'CYLINDER LINER KM148 NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR KM148', NULL, '0', 0, '2026-10-10 06:03:12', '2026-10-10 06:03:12', NULL, '10000709', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(710, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL KM160 CH', '1', 'CYLINDER LINER KM160 CH', 'سیلو  CH KM160', NULL, '0', 0, '2026-10-10 06:04:23', '2026-10-10 06:04:23', NULL, '10000710', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(711, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM160 NTR D', '1', 'CYLINDER LINER KM160 NTR (DIAMOND)', 'سیلو  D NTR KM160', NULL, '0', 0, '2026-10-10 06:05:16', '2026-10-10 06:05:16', NULL, '10000711', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(712, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL KM173 CH', '1', 'CYLINDER LINER KM173 CH', 'سیلو  CH KM173', NULL, '0', 0, '2026-10-10 06:06:13', '2026-10-10 06:06:13', NULL, '10000712', NULL, '0', NULL, 'KM173', '8409-9999', 'Standard', '0', '0', '0', 1),
(713, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM173 NTR D', '1', 'CYLINDER LINER KM173 NTR (DIAMOND)', 'سیلو  D NTR KM173', NULL, '0', 0, '2026-10-10 06:07:18', '2026-10-10 06:07:18', NULL, '10000713', NULL, '0', NULL, 'KM173', '8409-9999', 'Standard', '0', '0', '0', 1),
(714, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM186 NTR D', '1', 'CYLINDER LINER KM186 NTR (DIAMOND)', 'سیلو  D NTR KM186', NULL, '0', 0, '2026-10-10 06:08:05', '2026-10-10 06:08:05', NULL, '10000714', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(715, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL KM186 CH', '1', 'CYLINDER LINER KM186 CH', 'سیلو  CH KM186', NULL, '0', 0, '2026-10-10 06:09:09', '2026-10-10 06:09:09', NULL, '10000715', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(716, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL KM186 NTR D BL', '1', 'CYLINDER LINER KM186 NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR KM186', NULL, '0', 0, '2026-10-10 06:10:12', '2026-10-10 06:10:12', NULL, '10000716', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(717, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL LR4105 NTR D', '2', 'CYLINDER LINER LR4105 NTR (DIAMOND)', 'سیلو  D NTR LR4105', NULL, '0', 0, '2026-10-10 06:11:26', '2026-10-10 06:11:26', NULL, '10000717', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(718, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL LR4105 NTR D L', '1', 'CYLINDER LINER LR4105 NTR LONNG (DIAMOND)', 'سیلو لمبی  D NTR LR4105', NULL, '0', 0, '2026-10-10 06:12:40', '2026-10-10 06:12:40', NULL, '10000718', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(719, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CYL LR4108', '1', 'CYLINDER LINER LR4108', 'سیلو  LR4108', NULL, '0', 0, '2026-10-10 06:50:48', '2026-10-10 06:50:48', NULL, '10000719', NULL, '0', NULL, 'LR4108', '8409-9999', 'Standard', '0', '0', '0', 1),
(720, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL R175 CH', '1', 'CYLINDER LINER R175 CH', 'سیلو  CH R175', NULL, '0', 0, '2026-10-10 06:51:43', '2026-10-10 06:51:43', NULL, '10000720', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(721, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL R175 NTR D', '1', 'CYLINDER LINER R175 NTR (DIAMOND)', 'سیلو  D NTR R175', NULL, '0', 0, '2026-10-10 06:52:59', '2026-10-10 06:52:59', NULL, '10000721', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 2),
(722, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL R175 NTR D BL', '1', 'CYLINDER LINER R175 NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR R175', NULL, '0', 0, '2026-10-10 06:54:08', '2026-10-10 06:54:08', NULL, '10000722', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(723, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL R175 S', '1', 'CYLINDER LINER R175 SUN BRAND', 'سیلو سن برانڈ  R175', NULL, '0', 0, '2026-10-10 06:55:14', '2026-10-10 06:55:14', NULL, '10000723', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(724, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL R180 CH', '1', 'CYLINDER LINER R180 CH', 'سیلو  CH R180', NULL, '0', 0, '2026-10-10 06:56:43', '2026-10-10 06:56:43', NULL, '10000724', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(725, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL R180 NTR D', '2', 'CYLINDER LINER R180 NTR (DIAMOND)', 'سیلو  D NTR R180', NULL, '0', 0, '2026-10-10 06:57:40', '2026-10-10 06:57:40', NULL, '10000725', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(726, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL R180 NTR D BL', '1', 'CYLINDER LINER R180 NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR R180', NULL, '0', 0, '2026-10-10 06:58:43', '2026-10-10 06:58:43', NULL, '10000726', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(727, 4, '10', '1', NULL, 19, 1, 1, 'profile_only', 'CYL R180 S', '1', 'CYLINDER LINER R180 SUN BRAND', 'سیلو سن برانڈ  R180', NULL, '0', 0, '2026-10-10 06:59:41', '2026-10-10 06:59:41', NULL, '10000727', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(728, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL SD1120 CH', '1', 'CYLINDER LINER SD1120 CH', 'سیلو  CH SD1120', NULL, '0', 0, '2026-10-10 07:00:39', '2026-10-10 07:00:39', NULL, '10000728', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(729, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL SD1120 NTR D', '1', 'CYLINDER LINER SD1120 NTR (DIAMOND)', 'سیلو  D NTR SD1120', NULL, '0', 0, '2026-10-10 07:01:29', '2026-10-10 07:01:29', NULL, '10000729', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(730, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'CYL SD1120 NTR D BL', '1', 'CYLINDER LINER SD1120 NTR BLACK (DIAMOND)', 'سیلو بلیک لیزر  D NTR SD1120', NULL, '0', 0, '2026-10-10 07:02:31', '2026-10-10 07:02:31', NULL, '10000730', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(731, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL SD1125 CH', '1', 'CYLINDER LINER SD1125 CH', 'سیلو  CH SD1125', NULL, '0', 0, '2026-10-10 07:03:33', '2026-10-10 07:03:33', NULL, '10000731', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(732, 4, '10', '1', NULL, 5, 1, 1, 'profile_only', 'CYL SD1130 CH', '1', 'CYLINDER LINER SD1130 CH', 'سیلو  CH SD1130', NULL, '0', 0, '2026-10-10 07:06:12', '2026-10-10 07:06:12', NULL, '10000732', NULL, '0', NULL, 'SD1130', '8409-9999', 'Standard', '0', '0', '0', 1),
(733, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DC ST', '1', 'DIESEL CUPPA ST CHINA', 'ڈیزل کپہ چائینہ ST', NULL, '0', 0, '2026-10-10 07:12:39', '2026-10-10 07:12:39', NULL, '10000733', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(734, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'DPP 12HP NTR C', '1', 'DIESEL PUMP PLUG 12HP NTR (COMP)', 'ڈیزل پمپ پلگ مکمل NTR 12HP', NULL, '0', 0, '2026-10-10 07:14:26', '2026-10-10 07:14:26', NULL, '10000734', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(735, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DPP 16HP', '1', 'DIESEL PUMP PLUG 16HP', 'ڈیزل پمپ پلگ 16HP', NULL, '0', 0, '2026-10-10 07:26:24', '2026-10-10 07:26:24', NULL, '10000735', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(736, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DPP 18', '1', 'DIESEL PUMP PLUG 18', 'ڈیزل پمپ پلگ 18HP', NULL, '0', 0, '2026-10-10 07:27:29', '2026-10-10 07:27:29', NULL, '10000736', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(737, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'DPP 16HP NTR C', '1', 'DIESEL PUMP PLUG 16HP NTR (COMP)', 'ڈیزل پمپ پلگ مکمل NTR 16HP', NULL, '0', 0, '2026-10-10 07:28:24', '2026-10-10 07:28:24', NULL, '10000737', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(738, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'DPP 18HP NTR C', '1', 'DIESEL PUMP PLUG 18HP NTR (COMP)', 'ڈیزل پمپ پلگ مکمل NTR 18HP', NULL, '0', 0, '2026-10-10 07:29:11', '2026-10-10 07:29:11', NULL, '10000738', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(739, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DT 4HP', '1', 'DIESEL TANKI 4HP CHINA', 'ڈیزل ٹنکی چائینہ 4HP', NULL, '0', 0, '2026-10-10 07:31:10', '2026-10-10 07:31:10', NULL, '10000739', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(740, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DT 6HP', '1', 'DIESEL TANK 6HP CHINA', 'ڈیزل ٹنکی چائینہ 6HP', NULL, '0', 0, '2026-10-10 07:31:52', '2026-10-10 07:31:52', NULL, '10000740', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(741, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DT 6HP', '1', 'DIESEL TANK 6HP CHINA', 'ڈیزل ٹنکی چائینہ R175', NULL, '0', 0, '2026-10-10 07:32:41', '2026-10-10 07:32:41', NULL, '10000740', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(742, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DT 8HP', '1', 'DIESEL TANKI 8HP CHINA', 'ڈیزل ٹنکی چائینہ 8HP', NULL, '0', 0, '2026-10-10 07:33:51', '2026-10-10 07:33:51', NULL, '10000742', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(743, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'DV 12HP IJ', '1', 'DELIVERY VALVE 12HP IJ', 'ڈلیوری والو  IJ 12HP', NULL, '0', 0, '2026-10-10 08:16:20', '2026-10-10 08:16:20', NULL, '10000743', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(744, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'DV STP IJ', '1', 'DELIVERY VALVE STP IJ', 'ڈلیوری والو  IJ STP', NULL, '0', 0, '2026-10-10 08:17:04', '2026-10-10 08:17:04', NULL, '10000744', NULL, '0', NULL, 'STP', '8409-9999', 'Standard', '0', '0', '0', 1),
(745, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DVW 12HP', '1', 'DELIVERY VALVE WASHER 12HP CHINA', 'ڈلیوری والو واشر  12HP', NULL, '0', 0, '2026-10-10 08:18:48', '2026-10-10 08:18:48', NULL, '10000745', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(746, 4, '10', '1', '3', 21, 1, 0, 'profile_only', 'DW 10HP', '1', 'DAMBER WEIGHT 10HP CHINA', 'ڈمبر ویٹ چائینہ 10HP', NULL, '0', 0, '2026-10-10 08:20:26', '2026-10-10 08:20:58', NULL, '10000746', '0', '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(747, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DW LD', '1', 'DAMBER WEIGHT LD CHINA', 'ڈمبر ویٹ چائینہ  LD', NULL, '0', 0, '2026-10-10 08:21:42', '2026-10-10 08:21:42', NULL, '10000747', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(748, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FP 295', '1', 'FUEL PUM 295', 'فیول پمپ  295', NULL, '0', 0, '2026-10-10 08:22:38', '2026-10-10 08:22:38', NULL, '10000748', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(749, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DW 12DT', '1', 'DAMBER WEIGHT 12DT CHINA', 'ڈمبر ویٹ چائینہ 12DT', NULL, '0', 0, '2026-10-10 08:24:42', '2026-10-10 08:24:42', NULL, '10000749', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(750, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DW 20DT', '1', 'DAMBER WEIGHT 20DT CHINA', 'ڈمبر ویٹ چائینہ 20DT', NULL, '0', 0, '2026-10-10 08:25:22', '2026-10-10 08:25:22', NULL, '10000750', NULL, '0', NULL, '20DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(751, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'DW KM138', '1', 'DAMBER WEIGHT KM138 CHINA', 'ڈمبر ویٹ چائینہ KM138', NULL, '0', 0, '2026-10-10 08:26:02', '2026-10-10 08:26:02', NULL, '10000751', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(752, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FWC LR4105', '1', 'FREE WHEEL CARA LR4105 (129 TEETH)', 'فری ویل کڑہ (129) LR4105', NULL, '0', 0, '2026-10-10 08:28:59', '2026-10-10 08:28:59', NULL, '10000752', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(753, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FC 10HP', '1', 'FUEL COCK 10HP CHINA', 'فیول کاک چائینہ  10HP', NULL, '0', 0, '2026-10-10 08:32:57', '2026-10-10 08:32:57', NULL, '10000753', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(754, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FC 4HP', '1', 'FUEL COCK4HP CHINA', 'فیول کاک چائینہ  4HP', NULL, '0', 0, '2026-10-10 08:33:48', '2026-10-10 08:33:48', NULL, '10000754', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(755, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FC 4HP NTR', '1', 'FUEL COCK4HP NTR', 'فیول کاک  NTR 4HP', NULL, '0', 0, '2026-10-10 08:36:15', '2026-10-10 08:36:15', NULL, '10000755', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(756, 4, '10', '1', '3', 21, 1, 0, 'profile_only', 'FC 6HP', '1', 'FUEL COCK 6HP CHINA', 'فیول کاک چائینہ  R175', NULL, '0', 0, '2026-10-10 08:37:00', '2026-10-10 08:38:15', NULL, '10000756', '0', '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(757, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FC 6HP NTR', '1', 'FUEL COCK 6HP NTR', 'فیول کاک NTR R175', NULL, '0', 0, '2026-10-10 08:37:50', '2026-10-10 08:37:50', NULL, '10000757', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(758, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FC ST D', '1', 'FUEL COCK ST DAGI', 'فیول کاک دیگی چائینہ  ST', NULL, '0', 0, '2026-10-10 08:39:28', '2026-10-10 08:39:28', NULL, '10000758', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(759, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FC ST NTR', '1', 'FUEL COCK ST NTR', 'فیول کاک  NTR ST', NULL, '0', 0, '2026-10-10 08:40:12', '2026-10-10 08:40:12', NULL, '10000759', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1);
INSERT INTO `products` (`id`, `branch_id`, `creater_id`, `category_id`, `sub_category_id`, `brand_id`, `is_part`, `is_assembled`, `completion_status`, `item_code`, `unit_id`, `item_name`, `item_name_urdu`, `color`, `price`, `alert_quantity`, `created_at`, `updated_at`, `deleted_at`, `barcode_path`, `initial_stock`, `wholesale_price`, `image`, `model`, `hs_code`, `pack_type`, `pack_qty`, `piece_per_pack`, `loose_piece`, `type_id`) VALUES
(760, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FC ST S', '1', 'FUEL COCK ST SILVER', 'فیول کاک سلور چائینہ  ST', NULL, '0', 0, '2026-10-10 08:41:16', '2026-10-10 08:41:16', NULL, '10000760', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(761, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP 10HP HB', '1', 'FUEL PUMP 10HP HB', 'فیول پمپ  HB 10HP', NULL, '0', 0, '2026-10-10 08:51:15', '2026-10-10 08:51:15', NULL, '10000761', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(762, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP 12DT HB', '1', 'FUEL PUMP 12DT HB', 'فیول پمپ  HB 12DT', NULL, '0', 0, '2026-10-10 08:52:11', '2026-10-10 08:52:11', NULL, '10000762', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(763, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP 12HP HB', '1', 'FUEL PUMP 12HP HB', 'فیول پمپ  HB 12HP', NULL, '0', 0, '2026-10-10 08:53:13', '2026-10-10 08:53:13', NULL, '10000763', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(764, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'FP 12DT IJ', '1', 'FUEL PUMP 12DT IJ', 'فیول پمپ  IJ 12DT', NULL, '0', 0, '2026-10-10 08:54:20', '2026-10-10 08:54:20', NULL, '10000764', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(765, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FP 12DT NTR', '1', 'FUEL PUMP 12DT NTR', 'فیول پمپ  NTR 12DT', NULL, '0', 0, '2026-10-10 08:55:05', '2026-10-10 08:55:05', NULL, '10000765', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(766, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'FP 12HP ZH', '1', 'FUEL PUMP 12HP ZH', 'فیول پمپ  ZH 12HP', NULL, '0', 0, '2026-10-10 08:55:55', '2026-10-10 08:55:55', NULL, '10000766', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(767, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FP 12HP NTR', '2', 'FUEL PUMP 12HP NTR', 'فیول پمپ  NTR 12HP', NULL, '0', 0, '2026-10-10 08:56:42', '2026-10-10 08:56:42', NULL, '10000767', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(768, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP 16HP HB', '1', 'FUEL PUMP 16HP HB', 'فیول پمپ  HB 16HP', NULL, '0', 0, '2026-10-10 08:57:24', '2026-10-10 08:57:24', NULL, '10000768', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(769, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'FP 16HP ZH', '1', 'FUEL PUMP 16HP ZH', 'فیول پمپ  ZH 16HP', NULL, '0', 0, '2026-10-10 08:58:06', '2026-10-10 08:58:06', NULL, '10000769', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(770, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'FP 16HP IJ', '1', 'FUEL PUMP 16HP IJ', 'فیول پمپ  IJ 16HP', NULL, '0', 0, '2026-10-10 08:58:47', '2026-10-10 08:58:47', NULL, '10000770', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(771, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FP 16HP NTR', '1', 'FUEL PUMP 16HP NTR', 'فیول پمپ  NTR 16HP', NULL, '0', 0, '2026-10-10 08:59:31', '2026-10-10 08:59:31', NULL, '10000771', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(772, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP 18HP HB', '1', 'FUEL PUMP 18HP HB', 'فیول پمپ  HB 18HP', NULL, '0', 0, '2026-10-10 09:00:09', '2026-10-10 09:00:09', NULL, '10000772', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(773, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'FP 18HP ZH', '1', 'FUEL PUMP 18HP ZH', 'فیول پمپ  ZH 18HP', NULL, '0', 0, '2026-10-10 09:00:54', '2026-10-10 09:00:54', NULL, '10000773', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(774, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'FP 18HP IJ', '1', 'FUEL PUMP 18HP IJ', 'فیول پمپ  IJ 18HP', NULL, '0', 0, '2026-10-10 09:01:30', '2026-10-10 09:01:30', NULL, '10000774', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(775, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FP 18HP NTR', '1', 'FUEL PUMP 18HP NTR', 'فیول پمپ  NTR 18HP', NULL, '0', 0, '2026-10-10 09:02:05', '2026-10-10 09:02:05', NULL, '10000775', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(776, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP 25HP HB', '1', 'FUEL PUMP 25HP HB', 'فیول پمپ  HB 25HP', NULL, '0', 0, '2026-10-10 09:02:42', '2026-10-10 09:02:42', NULL, '10000776', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(777, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'FP 25HP ZH', '1', 'FUEL PUMP 25HP ZH', 'فیول پمپ  ZH 25HP', NULL, '0', 0, '2026-10-10 09:03:22', '2026-10-10 09:03:22', NULL, '10000777', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(778, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'FP 25HP IJ', '1', 'FUEL PUMP 25HP IJ', 'فیول پمپ  IJ 25HP', NULL, '0', 0, '2026-10-10 09:04:08', '2026-10-10 09:04:08', NULL, '10000778', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(779, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FP 25HP NTR', '1', 'FUEL PUMP 25HP NTR', 'فیول پمپ  NTR 25HP', NULL, '0', 0, '2026-10-10 09:04:58', '2026-10-10 09:04:58', NULL, '10000779', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(780, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP 4HP HB', '1', 'FUEL PUMP 4HP HB', 'فیول پمپ  HB 4HP', NULL, '0', 0, '2026-10-10 09:05:42', '2026-10-10 09:05:42', NULL, '10000780', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(781, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FP K4100', '1', 'FUEL PUMP K4100 CHINA', 'فیول پمپ  K4100', NULL, '0', 0, '2026-10-10 09:07:09', '2026-10-10 09:07:09', NULL, '10000781', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(782, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP KM130 HB', '1', 'FUEL PUMP KM130 HB', 'فیول پمپ  HB KM130', NULL, '0', 0, '2026-10-10 09:07:48', '2026-10-10 09:07:48', NULL, '10000782', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(783, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP KM138 HB', '1', 'FUEL PUMP KM138 HB', 'فیول پمپ  HB KM138', NULL, '0', 0, '2026-10-10 09:08:26', '2026-10-10 09:08:26', NULL, '10000783', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(784, 4, '10', '1', NULL, 3, 1, 1, 'profile_only', 'FP KM138 IJ', '1', 'FUEL PUMP KM138 IJ', 'فیول پمپ  IJ KM138', NULL, '0', 0, '2026-10-10 09:09:03', '2026-10-10 09:09:03', NULL, '10000784', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(785, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FP KM138 NTR', '1', 'FUEL PUMP KM138 NTR', 'فیول پمپ  NTR KM138', NULL, '0', 0, '2026-10-10 09:10:38', '2026-10-10 09:10:38', NULL, '10000785', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(786, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP KM186 HB', '1', 'FUEL PUMP KM186 HB', 'فیول پمپ  HB KM186', NULL, '0', 0, '2026-10-12 05:04:00', '2026-10-12 05:04:00', NULL, '10000786', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(787, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FP LR4105', '1', 'FUEL PUMP LR4105', 'فیول پمپ  LR4105', NULL, '0', 0, '2026-10-12 05:04:43', '2026-10-12 05:04:43', NULL, '10000787', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(788, 4, '10', '1', NULL, 4, 1, 1, 'profile_only', 'FP 6HP HB', '1', 'FUEL PUMP 6HP HB', 'فیول پمپ  HB R175', NULL, '0', 0, '2026-10-12 05:05:25', '2026-10-12 05:05:25', NULL, '10000788', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(789, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'FP 6HP NTR', '1', 'FUEL PUMP 6HP NTR', 'فیول پمپ  NTR R175', NULL, '0', 0, '2026-10-12 05:06:12', '2026-10-12 05:06:12', NULL, '10000789', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(790, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FP 295', '1', 'FUEL PUMP 295', 'فیول پمپ  295', NULL, '0', 0, '2026-10-12 05:06:52', '2026-10-12 05:06:52', NULL, '10000790', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(791, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 10HP NTR', '1', 'GASKET 10HP NTR', 'گسکیٹ  NTR 10HP', NULL, '0', 0, '2026-10-12 05:10:08', '2026-10-12 05:10:08', NULL, '10000791', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(792, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 12DT NTR BL', '1', 'GASKET 12DT NTR (BLACK)', 'گسکیٹ بلیک NTR 12DT', NULL, '0', 0, '2026-10-12 05:14:59', '2026-10-12 05:14:59', NULL, '10000792', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(793, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 12DT NTR S', '1', 'GASKET 12DT NTR (SILVER)', 'گسکیٹ سلور NTR 12DT', NULL, '0', 0, '2026-10-12 05:16:21', '2026-10-12 05:16:21', NULL, '10000793', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(794, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 12HP NTR BL', '1', 'GASKET 12HP NTR (BLACK)', 'گسکیٹ بلیک NTR 12HP', NULL, '0', 0, '2026-10-12 05:17:04', '2026-10-12 05:17:04', NULL, '10000794', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(795, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 12HP NTR S', '1', 'GASKET 12HP NTR (SILVER)', 'گسکیٹ سلور NTR 12DT', NULL, '0', 0, '2026-10-12 05:18:15', '2026-10-12 05:18:15', NULL, '10000795', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(796, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 16DT NTR', '1', 'GASKET 16DT NTR (BLACK)', 'گسکیٹ بلیک NTR 16DT', NULL, '0', 0, '2026-10-12 05:20:04', '2026-10-12 05:20:04', NULL, '10000796', NULL, '0', NULL, '16DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(797, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 16HP NTR BL', '1', 'GASKET 16HP NTR (BLACK)', 'گسکیٹ بلیک  NTR 16HP', NULL, '0', 0, '2026-10-12 05:21:21', '2026-10-12 05:21:21', NULL, '10000797', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(798, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 16HP NTR S', '1', 'GASKET 16HP NTR (SILVER)', 'گسکیٹ سلور NTR 16HP', NULL, '0', 0, '2026-10-12 05:23:10', '2026-10-12 05:23:10', NULL, '10000798', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(799, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 16LD NTR BL', '1', 'GASKET 16LD NTR (BLACK)', 'گسکیٹ بلیک  NTR16LD', NULL, '0', 0, '2026-10-12 05:24:02', '2026-10-12 05:24:02', NULL, '10000799', NULL, '0', NULL, '16LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(800, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GS 16LD NTR S', '1', 'GASKET 16LD NTR (SILVER)', 'گسکیٹ سلور  NTR 16LD', NULL, '0', 0, '2026-10-12 05:25:11', '2026-10-12 05:25:11', NULL, '10000800', NULL, '0', NULL, '16LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(801, 4, '10', '1', '3', 1, 1, 0, 'profile_only', 'GK 18DT NTR BL', '1', 'GASKET 18DT NTR (BLACK)', 'گسکیٹ بلیک NTR 18DT', NULL, '0', 0, '2026-10-12 05:26:24', '2026-10-12 05:27:58', NULL, '10000801', '0', '0', NULL, '18DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(802, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 18HP NTR BL', '1', 'GASKET 18HP NTR (BLACK)', 'گسکیٹ بلیک  NTR 18HP', NULL, '0', 0, '2026-10-12 05:27:11', '2026-10-12 05:27:11', NULL, '10000802', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(803, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GP 18HP NTR S', '1', 'GASKET 18HP NTR (SILVER)', 'گسکیٹ سلور  NTR 18HP', NULL, '0', 0, '2026-10-12 05:28:58', '2026-10-12 05:28:58', NULL, '10000803', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(804, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 18LD NTR BL', '1', 'GASKET 18LD NTR (BLACK)', 'گسکیٹ بلیک  NTR 18LD', NULL, '0', 0, '2026-10-12 05:29:47', '2026-10-12 05:29:47', NULL, '10000804', NULL, '0', NULL, '18LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(805, 4, '10', '1', '3', 1, 1, 0, 'profile_only', 'GK 20DF NTR BL', '1', 'GASKET 20DF NTR (BLACK)', 'گسکیٹ بلیک  NTR 20DF', NULL, '0', 0, '2026-10-12 05:30:46', '2026-10-12 05:31:08', NULL, '10000805', '0', '0', NULL, '20DF', '8409-9999', 'Standard', '0', '0', '0', 2),
(806, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'NW 16HP C', '1', 'NOZZAL WASHER 16HP COPPER', 'نوزل واشر 16HP کاپر', NULL, '0', 0, '2026-10-12 05:31:27', '2026-10-12 05:31:27', NULL, '10000805', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(807, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 20DT NTR BL', '1', 'GASKET 20DT NTR (BLACK)', 'گسکیٹ بلیک NTR 20DT', NULL, '0', 0, '2026-10-12 05:32:00', '2026-10-12 05:32:00', NULL, '10000806', NULL, '0', NULL, '20DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(808, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 20HP NTR BL', '1', 'GASKET 20HP NTR (BLACK)', 'گسکیٹ بلیک  NTR 20HP', NULL, '0', 0, '2026-10-12 05:33:04', '2026-10-12 05:33:04', NULL, '10000808', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(809, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 20HP NTR S', '1', 'GASKET 20HP NTR (SILVER)', 'گسکیٹ سلور NTR 20HP', NULL, '0', 0, '2026-10-12 05:34:30', '2026-10-12 05:34:30', NULL, '10000809', NULL, '0', NULL, '20HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(810, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 20LD NTR BL', '1', 'GASKET 20LD NTR (BLACK)', 'گسکیٹ بلیک  NTR 20LD', NULL, '0', 0, '2026-10-12 05:35:29', '2026-10-12 05:35:29', NULL, '10000810', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(811, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 20LD NTR S', '1', 'GASKET 20LD NTR (SILVER)', 'گسکیٹ سلور  NTR 20LD', NULL, '0', 0, '2026-10-12 05:36:55', '2026-10-12 05:36:55', NULL, '10000811', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(812, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 295 23 H', '1', 'GASKET 295 23 (HOLES)', 'گسکیٹ 295  23 سوراخ', NULL, '0', 0, '2026-10-12 05:39:38', '2026-10-12 05:39:38', NULL, '10000812', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(813, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 295 24 H', '1', 'GASKET 295 24 (HOLES)', 'گسکیٹ 295  24 سوراخ', NULL, '0', 0, '2026-10-12 05:40:33', '2026-10-12 05:40:33', NULL, '10000813', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(814, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 2105 S', '1', 'GASKET 2105 NTR (SELF START)', 'گسکیٹ سلف سٹارٹ NTR 2105', NULL, '0', 0, '2026-10-12 05:42:44', '2026-10-12 05:42:44', NULL, '10000814', NULL, '0', NULL, '2105', '8409-9999', 'Standard', '0', '0', '0', 1),
(815, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 2110 NTR', '1', 'GASKET 2110 NTR', 'گسکیٹ 2110', NULL, '0', 0, '2026-10-12 05:43:29', '2026-10-12 05:43:29', NULL, '10000815', NULL, '0', NULL, '2110', '8409-9999', 'Standard', '0', '0', '0', 1),
(816, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 23DT NTR', '1', 'GASKET 23DT NTR', 'گسکیٹ  NTR 23DT', NULL, '0', 0, '2026-10-12 05:44:20', '2026-10-12 05:44:20', NULL, '10000816', NULL, '0', NULL, '23DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(817, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 23HP NTR', '1', 'GASKET 23HP NTR', 'گسکیٹ  NTR 23HP', NULL, '0', 0, '2026-10-12 05:45:04', '2026-10-12 05:45:04', NULL, '10000817', NULL, '0', NULL, '23HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(818, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 2105 NTR HS', '2', 'GASK 2105 NTR (HANDEL START)', 'گسکیٹ ھینڈل سٹارٹ  NTR 2105', NULL, '0', 0, '2026-10-12 05:47:11', '2026-10-12 05:47:11', NULL, '10000818', NULL, '0', NULL, '2105', '8409-9999', 'Standard', '0', '0', '0', 1),
(819, 4, '10', '1', '3', 1, 1, 0, 'profile_only', 'GK 25DF NTR BL', '1', 'GASKET 25DF NTR (BLACK)', 'گسکیٹ بلیک  NTR 25DF', NULL, '0', 0, '2026-10-12 05:48:46', '2026-10-12 05:51:58', NULL, '10000819', '0', '0', NULL, '25DF', '8409-9999', 'Standard', '0', '0', '0', 1),
(820, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 25HP NTR BL', '1', 'GASKET 25HP NTR (BLACK)', 'گسکیٹ بلیک  NTR 25HP', NULL, '0', 0, '2026-10-12 05:51:02', '2026-10-12 05:51:02', NULL, '10000820', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(821, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 25HP NTR S', '1', 'GASKET 25HP NTR (SILVER)', 'گسکیٹ سلور NTR 25HP', NULL, '0', 0, '2026-10-12 05:53:04', '2026-10-12 05:53:04', NULL, '10000821', NULL, '0', NULL, '25HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(822, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'NW 12HP C', '1', 'NOZZAL WASHER 18HP COPPER', 'نوزل واشر 18HP کاپر', NULL, '0', 0, '2026-10-12 05:53:08', '2026-10-12 05:53:08', NULL, '10000821', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(823, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 25LD NTR BL', '1', 'GASKET 25LD NTR (BLACK)', 'گسکیٹ بلیک  NTR 25LD', NULL, '0', 0, '2026-10-12 05:53:47', '2026-10-12 05:53:47', NULL, '10000823', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(824, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 25LD NTR S', '1', 'GASKET 25LD NTR (SILVER)', 'گسکیٹ سلور NTR 25LD', NULL, '0', 0, '2026-10-12 05:55:12', '2026-10-12 05:55:12', NULL, '10000824', NULL, '0', NULL, '25LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(825, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 2100 NTR 23 H', '1', 'GASKET 2100 NTR 23 (HOLES)', 'گسکیٹ 2100  23 سوراخ', NULL, '0', 0, '2026-10-12 05:58:44', '2026-10-12 05:58:44', NULL, '10000825', NULL, '0', NULL, '2100', '8409-9999', 'Standard', '0', '0', '0', 1),
(826, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'P 20HP L', '1', 'PISTON 20HP LOCAL', 'پسٹن لوکل 20HP', NULL, '0', 0, '2026-10-12 05:59:05', '2026-10-12 05:59:05', NULL, '10000825', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(827, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 2100 NTR 24 H', '1', 'GASKET 2100 NTR 24 (HOLES)', 'گسکیٹ 2100  24 سوراخ', NULL, '0', 0, '2026-10-12 05:59:32', '2026-10-12 05:59:32', NULL, '10000826', NULL, '0', NULL, '2100', '8409-9999', 'Standard', '0', '0', '0', 1),
(828, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'P 20LD L', '1', 'PISTON 20LD LOCAL', 'پسٹن لوکل 20LD', NULL, '0', 0, '2026-10-12 06:00:30', '2026-10-12 06:00:30', NULL, '10000827', NULL, '0', NULL, '20LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(829, 4, '9', '1', '3', 22, 1, 0, 'profile_only', 'CW ST L', '1', 'CHAN WEIGHT ST LOCAL', 'چن ویٹ ST لوکل', NULL, '0', 0, '2026-10-12 06:01:51', '2026-10-12 06:03:31', NULL, '10000829', '0', '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(830, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'CW ST L WB', '1', 'CHAN WEIGHT ST LOCAL WITH BUSH', 'چن ویٹ ST لوکل بمہ بش', NULL, '0', 0, '2026-10-12 06:05:36', '2026-10-12 06:05:36', NULL, '10000830', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(831, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'GOV ST L', '1', 'GOVERNER ST LOCAL', 'گورنر ST لوکل', NULL, '0', 0, '2026-10-12 06:07:24', '2026-10-12 06:07:24', NULL, '10000831', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(832, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'RL ST L D', '1', 'RACE LATO ST LOCAL DAGI', 'ریس لاٹو ST لوکل دیگی', NULL, '0', 0, '2026-10-12 06:08:59', '2026-10-12 06:08:59', NULL, '10000832', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(833, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WBF ST DAGI', '1', 'WATER BODY FLUNCH ST DAGI', 'واٹر باڈی فلنچ ST دیگی', NULL, '0', 0, '2026-10-12 06:10:31', '2026-10-12 06:10:31', NULL, '10000833', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(834, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'RL DT L D', '1', 'RACE LATO DT LOCAL DAGI', 'ریس لاٹو DT لوکل دیگی', NULL, '0', 0, '2026-10-12 06:11:46', '2026-10-12 06:11:46', NULL, '10000834', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(835, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'F 295', '1', 'FAN 295', 'پنکھا 295', NULL, '0', 0, '2026-10-12 06:12:59', '2026-10-12 06:12:59', NULL, '10000835', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(836, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'F 6105', '1', 'FAN 6105', 'پنکھا 6105', NULL, '0', 0, '2026-10-12 06:14:32', '2026-10-12 06:14:32', NULL, '10000836', NULL, '0', NULL, '6105', '8541-4300', 'Standard', '0', '0', '0', 1),
(837, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'F K4100', '1', 'FAN K4100', 'پنکھا K4100', NULL, '0', 0, '2026-10-12 06:50:44', '2026-10-12 06:50:44', NULL, '10000837', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(838, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'F LR4105', '1', 'FAN LR4105', 'پنکھا LR4105', NULL, '0', 0, '2026-10-12 06:53:14', '2026-10-12 06:53:14', NULL, '10000838', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(839, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'F YTR108', '1', 'FAN YTR108', 'پنکھا YTR4108', NULL, '0', 0, '2026-10-12 06:56:20', '2026-10-12 06:56:20', NULL, '10000839', NULL, '0', NULL, 'YTR4108', '8541-4300', 'Standard', '0', '0', '0', 1),
(840, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'FP DT L', '1', 'FIBER PLATE DT LOHA', 'فائبر پلیٹ DT لوھا', NULL, '0', 0, '2026-10-12 06:58:24', '2026-10-12 06:58:24', NULL, '10000840', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(841, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 16HP HX', '1', 'HEAD 16HP HX', 'ہیڈ  HX 16HP', NULL, '0', 0, '2026-10-12 07:02:49', '2026-10-12 07:02:49', NULL, '10000841', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(842, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GK 495', '1', 'GASKET 495A CHINA', 'گسکیٹ چائینہ  495A', NULL, '0', 0, '2026-10-12 07:04:17', '2026-10-12 07:04:17', NULL, '10000842', NULL, '0', NULL, '495A', '8409-9999', 'Standard', '0', '0', '0', 1),
(843, 4, '10', '1', '3', 1, 1, 0, 'profile_only', 'GK 5HP NTR', '1', 'GASKET 5HP NTR', 'گسکیٹ NTR R175-II', NULL, '0', 0, '2026-10-12 07:05:10', '2026-10-12 07:09:56', NULL, '10000843', '0', '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(844, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 6HP NTR BL', '1', 'GASKET 6HP NTR (BLACK)', 'گسکیٹ بلیک  NTR R175', NULL, '0', 0, '2026-10-12 07:06:19', '2026-10-12 07:06:19', NULL, '10000844', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(845, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'HEAD 16HP J', '1', 'HEAD 16HP JAVED', 'ہیڈ 16HP جاوید', NULL, '0', 0, '2026-10-12 07:07:03', '2026-10-12 07:07:03', NULL, '10000842', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(846, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 6HP NTR S', '1', 'GASKET 6HP NTR (SILVER)', 'گسکیٹ سلور  NTR R175', NULL, '0', 0, '2026-10-12 07:07:09', '2026-10-12 07:07:09', NULL, '10000845', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(847, 4, '10', '1', '3', 1, 1, 0, 'profile_only', 'GK 7HP NTR', '1', 'GASKET 7HP NTR', 'گسکیٹ  NTR N180', NULL, '0', 0, '2026-10-12 07:07:50', '2026-10-12 07:08:44', NULL, '10000847', '0', '0', NULL, '7HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(848, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 8HP NTR BL', '1', 'GASKET 8HP NTR (BLACK)', 'گسکیٹ بلیک  NTR R180', NULL, '0', 0, '2026-10-12 07:10:41', '2026-10-12 07:10:41', NULL, '10000848', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(849, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK 8HP NTR S', '1', 'GASKET 8HP NTR (SILVER)', 'گسکیٹ سلور  NTR R180', NULL, '0', 0, '2026-10-12 07:11:27', '2026-10-12 07:11:27', NULL, '10000849', NULL, '0', NULL, '8HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(850, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 16HP K', '1', 'HEAD 16HP KHAKI', 'ہیڈ 16HP خاکی', NULL, '0', 0, '2026-10-12 07:11:56', '2026-10-12 07:11:56', NULL, '10000848', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(851, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GK K4100', '1', 'GK K4100', 'گسکیٹ  K4100', NULL, '0', 0, '2026-10-12 07:12:49', '2026-10-12 07:12:49', NULL, '10000850', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(852, 4, '10', '2', NULL, 21, 1, 1, 'profile_only', 'GK K4102', '1', 'GASKET K4102', 'گسکیٹ  K4102', NULL, '0', 0, '2026-10-12 07:13:29', '2026-10-12 07:13:29', NULL, '10000852', NULL, '0', NULL, 'K4102', '8409-9999', 'Standard', '0', '0', '0', 1),
(853, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK KM138 NTR BL', '1', 'GASKET KM138 NTR (BLACK)', 'گسکیٹ بلیک  NTR KM138', NULL, '0', 0, '2026-10-12 07:14:16', '2026-10-12 07:14:16', NULL, '10000853', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(854, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK KM138 NTR S', '1', 'GASKET KM138 NTR (SILVER)', 'گسکیٹ سلور  NTR KM138', NULL, '0', 0, '2026-10-12 07:15:11', '2026-10-12 07:15:11', NULL, '10000854', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(855, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK KM130 NTR BL', '1', 'GASKET KM130 NTR (BLACK)', 'گسکیٹ بلیک  NTR KM130', NULL, '0', 0, '2026-10-12 07:15:58', '2026-10-12 07:15:58', NULL, '10000855', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(856, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK KM130 NTR S', '1', 'GASKET KM130 NTR (SILVER)', 'گسکیٹ سلور  NTR KM130', NULL, '0', 0, '2026-10-12 07:16:58', '2026-10-12 07:16:58', NULL, '10000856', NULL, '0', NULL, 'KM130', '8409-9999', 'Standard', '0', '0', '0', 1),
(857, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK KM148 NTR BL', '1', 'GASKET KM148 NTR (BLACK)', 'گسکیٹ بلیک  NTR KM148', NULL, '0', 0, '2026-10-12 07:17:43', '2026-10-12 07:17:43', NULL, '10000857', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(858, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK KM148 NTR S', '1', 'GASKET KM148 NTR (SILVER)', 'گسکیٹ سلور  NTR KM148', NULL, '0', 0, '2026-10-12 07:18:55', '2026-10-12 07:18:55', NULL, '10000858', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(859, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK KM160 NTR BL', '1', 'GASKET KM160 NTR (BLACK)', 'گسکیٹ بلیک  NTR KM160', NULL, '0', 0, '2026-10-12 07:19:49', '2026-10-12 07:19:49', NULL, '10000859', NULL, '0', NULL, 'KM160', '8409-9999', 'Standard', '0', '0', '0', 1),
(860, 4, '10', '1', '3', 1, 1, 0, 'profile_only', 'GK KM173 NTR BLACK)', '1', 'GASKET KM173 NTR (BLACK)', 'گسکیٹ بلیک  NTR KM173', NULL, '0', 0, '2026-10-12 07:20:46', '2026-10-12 07:21:21', NULL, '10000860', '0', '0', NULL, 'KM173', '8409-9999', 'Standard', '0', '0', '0', 1),
(861, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 16HP NTR', '1', 'HEAD 16HP NTR', 'ہیڈ NTR 16HP', NULL, '0', 0, '2026-10-12 07:21:58', '2026-10-12 07:21:58', NULL, '10000858', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(862, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK KM186 NTR BL', '1', 'GASKET KM186 NTR (BLACK)', 'گسکیٹ بلیک  NTR KM186', NULL, '0', 0, '2026-10-12 07:22:13', '2026-10-12 07:22:13', NULL, '10000861', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(863, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK KM186 NTR S', '1', 'GASKET KM186 NTR (SILVER)', 'گسکیٹ سلور  NTR KM186', NULL, '0', 0, '2026-10-12 07:23:06', '2026-10-12 07:23:06', NULL, '10000863', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(864, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'HEAD 16HP NTR LN', '1', 'HEAD 16HP NTR LONG NOZZAL', 'ہیڈ لمبی نوزل NTR 16HP', NULL, '0', 0, '2026-10-12 07:23:46', '2026-10-12 07:23:46', NULL, '10000863', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(865, 4, '10', '1', '3', 21, 1, 0, 'profile_only', 'GK LR4105', '1', 'GASKET LR4105', 'گسکیٹ  LR4105', NULL, '0', 0, '2026-10-12 07:24:18', '2026-10-12 07:24:50', NULL, '10000864', '0', '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(866, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GK LR6105', '1', 'GASKET LR6105', 'گسکیٹ  LR6105', NULL, '0', 0, '2026-10-12 07:25:50', '2026-10-12 07:25:50', NULL, '10000866', NULL, '0', NULL, 'LR6105', '8409-9999', 'Standard', '0', '0', '0', 1),
(867, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK SD1120 NTR BL', '1', 'GASKET SD1120 NTR (BLACK)', 'گسکیٹ بلیک  NTR SD1120', NULL, '0', 0, '2026-10-12 07:26:42', '2026-10-12 07:26:42', NULL, '10000867', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(868, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK SD1120 NTR S', '1', 'GASKET SD1120 NTR (SILVER)', 'گسکیٹ سلور  NTR SD1120', NULL, '0', 0, '2026-10-12 07:27:52', '2026-10-12 07:27:52', NULL, '10000868', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(869, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK SD1125 NTR BL', '1', 'GASKET SD1125 NTR (BLACK)', 'گسکیٹ بلیک  NTR SD1125', NULL, '0', 0, '2026-10-12 07:28:40', '2026-10-12 07:28:40', NULL, '10000869', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(870, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK SD1125 NTR S', '1', 'GASKET SD1125 NTR (SILVER)', 'گسکیٹ سلور  NTR SD1125', NULL, '0', 0, '2026-10-12 07:29:36', '2026-10-12 07:29:36', NULL, '10000870', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(871, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GK SD1130 NTR BL', '1', 'GASKET SD1130 NTR (BLACK)', 'گسکیٹ بلیک  NTR SD1130', NULL, '0', 0, '2026-10-12 07:30:51', '2026-10-12 07:30:51', NULL, '10000871', NULL, '0', NULL, 'SD1130', '8409-9999', 'Standard', '0', '0', '0', 1),
(872, 4, '10', '1', NULL, 35, 1, 1, 'profile_only', 'GK YD4102', '1', 'GASKET YD4102', 'گسکیٹ  YD4102', NULL, '0', 0, '2026-10-12 07:32:18', '2026-10-12 07:32:18', NULL, '10000872', NULL, '0', NULL, 'YD4102', '8409-9999', 'Standard', '0', '0', '0', 1),
(873, 4, '10', '1', NULL, 33, 1, 1, 'profile_only', 'GK YTR4108', '1', 'GASKET YTR4108', 'گسکیٹ  YTR4108', NULL, '0', 0, '2026-10-12 07:33:02', '2026-10-12 07:33:02', NULL, '10000873', NULL, '0', NULL, 'YTR4108', '8409-9999', 'Standard', '0', '0', '0', 1),
(874, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 16HP NTR C', '1', 'HEAD 16HP NTR COMPLETE', 'ہیڈ NTR 16HP مکمل', NULL, '0', 0, '2026-10-12 07:35:23', '2026-10-12 07:35:23', NULL, '10000865', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(875, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 16LD LN', '1', 'HEAD 16LD LONG NOZZAL', 'ہیڈ 16LD لمبی نوزل', NULL, '0', 0, '2026-10-12 07:37:51', '2026-10-12 07:37:51', NULL, '10000875', NULL, '0', NULL, '16LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(876, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 16LD SN', '1', 'HEAD 16LD SMALL NOZZAL', 'ہیڈ چھوٹی نوزل 16LD', NULL, '0', 0, '2026-10-12 07:40:30', '2026-10-12 07:40:30', NULL, '10000876', NULL, '0', NULL, '16LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(877, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 20DF HX', '1', 'HEAD 20DF HX', 'ہیڈ HX 20DF', NULL, '0', 0, '2026-10-12 07:41:36', '2026-10-12 07:41:36', NULL, '10000877', NULL, '0', NULL, '20DF', '8541-4300', 'Standard', '0', '0', '0', 1),
(878, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 20DF O', '1', 'HEAD 20DF OLD', 'ہیڈ 20DF پرانا', NULL, '0', 0, '2026-10-12 07:42:38', '2026-10-12 07:42:38', NULL, '10000878', NULL, '0', NULL, '20DF', '8541-4300', 'Standard', '0', '0', '0', 1),
(879, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 20DT', '1', 'HEAD 20DT ZH1110', 'ہیڈ 20DT', NULL, '0', 0, '2026-10-12 07:43:38', '2026-10-12 07:43:38', NULL, '10000879', NULL, '0', NULL, '20DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(880, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 20HP', '1', 'HEAD 20HP KHAKHI PACKING', 'ہیڈ 20HP خاکی ڈبہ', NULL, '0', 0, '2026-10-12 07:51:19', '2026-10-12 07:51:19', NULL, '10000880', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(881, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 20HP A HX', '1', 'HEAD 20HP HX', 'ہیڈ HX 20HP', NULL, '0', 0, '2026-10-12 07:52:26', '2026-10-12 07:52:26', NULL, '10000881', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(882, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 20HP C', '1', 'HEAD 20HP COMPLETE', 'ہیڈ 20HP مکمل', NULL, '0', 0, '2026-10-12 07:53:50', '2026-10-12 07:53:50', NULL, '10000882', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(883, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'HEAD 20HP NTR C', '1', 'HEAD 20HP NTR COMPLETE', 'ہیڈ NTR 20HP مکمل', NULL, '0', 0, '2026-10-12 07:55:23', '2026-10-12 07:55:23', NULL, '10000883', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(884, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 20LD COMPLETE', '1', 'HEAD 20LD COMPLETE', 'ہیڈ 20LD مکمل', NULL, '0', 0, '2026-10-12 08:19:47', '2026-10-12 08:19:47', NULL, '10000884', NULL, '0', NULL, '20LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(885, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 20LD HX', '1', 'HEAD 20LD HX', 'ہیڈ  HX 20LD', NULL, '0', 0, '2026-10-12 08:23:27', '2026-10-12 08:23:27', NULL, '10000885', NULL, '0', NULL, '20LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(886, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 2105QC', '1', 'HEAD 2105QC SELF START', 'ھیڈ 2105QC سلف سٹارٹ', NULL, '0', 0, '2026-10-12 08:30:29', '2026-10-12 08:30:29', NULL, '10000886', NULL, '0', NULL, '2105QC', '8541-4300', 'Standard', '0', '0', '0', 1),
(887, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 23DT', '1', 'HEAD 23DT (ZH1115)', 'ہیڈ   23DT', NULL, '0', 0, '2026-10-12 08:33:28', '2026-10-12 08:33:28', NULL, '10000887', NULL, '0', NULL, '23DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(888, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 24HP', '1', 'HEAD 24HP HANDLE START', 'ہیڈ 24HP  ھینڈل سٹارٹ', NULL, '0', 0, '2026-10-12 08:35:51', '2026-10-12 08:35:51', NULL, '10000888', NULL, '0', NULL, '24HP', '8409', 'Standard', '0', '0', '0', 1),
(889, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'HEAD 25HP NTR', '1', 'HEAD 25HP NTR', 'ہیڈ  NTR 25HP', NULL, '0', 0, '2026-10-12 08:37:10', '2026-10-12 08:37:10', NULL, '10000889', NULL, '0', NULL, '25HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(890, 4, '10', '1', NULL, 36, 1, 1, 'profile_only', 'GRS 10HP PY', '1', 'GEAR SET 10HP PY', 'گراری سیٹ  PY 10HP', NULL, '0', 0, '2026-10-12 08:38:11', '2026-10-12 08:38:11', NULL, '10000889', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(891, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 295 23 H', '1', 'HEAD 295 23 HOLES', 'ھیڈ 295 23 سوراخ', NULL, '0', 0, '2026-10-12 08:38:40', '2026-10-12 08:38:40', NULL, '10000890', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(892, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GRS 6HP', '1', 'GEAR SET 6HP CHINA', 'گراری سیٹ  6HP', NULL, '0', 0, '2026-10-12 08:39:12', '2026-10-12 08:39:12', NULL, '10000891', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(893, 4, '9', '1', NULL, NULL, 1, 1, 'profile_only', 'HEAD 295 24 H', '1', 'HEAD 295 24 HOLES', 'ھیڈ 295 24  سوراخ', NULL, '0', 0, '2026-10-12 08:39:58', '2026-10-12 08:39:58', NULL, '10000892', NULL, '0', NULL, '295', '8409', 'Standard', '0', '0', '0', 1),
(894, 4, '10', '1', '3', 14, 1, 0, 'profile_only', 'GRS DT FT', '1', 'GEAR SET DT FT', 'گراری سیٹ  بلیک FT 12DT', NULL, '0', 0, '2026-10-12 08:42:40', '2026-10-12 08:43:30', NULL, '10000894', '0', '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(895, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 4HP', '1', 'HEAD 4HP WITHOUT PLATE', 'ہیڈ 4HP بغیر پلیٹ', NULL, '0', 0, '2026-10-12 08:44:29', '2026-10-12 08:44:29', NULL, '10000894', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(896, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GRS DT NTR', '1', 'GEAR SET DT NTR', 'گراری سیٹ  NTR 12DT', NULL, '0', 0, '2026-10-12 08:44:32', '2026-10-12 08:44:32', NULL, '10000895', NULL, '0', NULL, '12DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(897, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GRS K4100', '1', 'GEAR SET K4100', 'گراری سیٹ   K4100', NULL, '0', 0, '2026-10-12 08:45:13', '2026-10-12 08:45:13', NULL, '10000897', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(898, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'GRS KM138 FT BL', '1', 'GEAR SET KM138 FT (BLACK)', 'گراری سیٹ  بلیک  FT KM138', NULL, '0', 0, '2026-10-12 08:46:08', '2026-10-12 08:46:08', NULL, '10000898', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(899, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GRS KM138 NTR', '1', 'GEAR SET KM138 NTR', 'گراری سیٹ  NTR KM138', NULL, '0', 0, '2026-10-12 08:46:52', '2026-10-12 08:46:52', NULL, '10000899', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(900, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'GRS KM138 NTR D', '1', 'GEAR SET KM138 NTR (DIAMOND)', 'گراری سیٹ  D NTR KM138', NULL, '0', 0, '2026-10-12 08:47:48', '2026-10-12 08:47:48', NULL, '10000900', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(901, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 4HP BP', '1', 'HEAD 4HP WITH PLATE', 'ہیڈ 4HP بمہ پلیٹ', NULL, '0', 0, '2026-10-12 08:47:59', '2026-10-12 08:47:59', NULL, '10000899', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(902, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'GRS KM138 ZH', '1', 'GEAR SET KM138 ZH', 'گراری سیٹ  ZH KM138', NULL, '0', 0, '2026-10-12 08:48:31', '2026-10-12 08:48:31', NULL, '10000901', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(903, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'GRS LD FT BL', '1', 'GEAR SET LD FT (BLACK)', 'گراری سیٹ  بلیک  FT LD', NULL, '0', 0, '2026-10-12 08:49:41', '2026-10-12 08:49:41', NULL, '10000903', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(904, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GRS LD NTR', '1', 'GEAR SET LD NTR', 'گراری سیٹ  NTR LD', NULL, '0', 0, '2026-10-12 08:50:33', '2026-10-12 08:50:33', NULL, '10000904', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(905, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 5HP', '1', 'HEAD 5HP R175-II', 'ھیڈ R175-11     5HP', NULL, '0', 0, '2026-10-12 08:50:49', '2026-10-12 08:50:49', NULL, '10000902', NULL, '0', NULL, '5HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(906, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'GRS LD NTR D', '1', 'GEAR SET LD NTR (DIAMOND)', 'گراری سیٹ  D NTR LD', NULL, '0', 0, '2026-10-12 08:51:35', '2026-10-12 08:51:35', NULL, '10000905', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(907, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'GRS LD ZH', '1', 'GEAR SET LD ZH', 'گراری سیٹ  ZH LD', NULL, '0', 0, '2026-10-12 08:53:33', '2026-10-12 08:53:33', NULL, '10000907', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(908, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GRS LR4105', '1', 'GEAR SET LR4105', 'گراری سیٹ  LR4105', NULL, '0', 0, '2026-10-12 08:54:33', '2026-10-12 08:54:33', NULL, '10000908', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(909, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'GRS SD1125 ZH', '1', 'GEAR SET SD1125 ZH', 'گراری سیٹ  ZH SD1125', NULL, '0', 0, '2026-10-12 08:55:17', '2026-10-12 08:55:17', NULL, '10000909', NULL, '0', NULL, 'SD1125', '8409-9999', 'Standard', '0', '0', '0', 1),
(910, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'GRS ST FT BL', '1', 'GEAR SET ST FT (BLACK)', 'گراری سیٹ  بلیک  FT ST', NULL, '0', 0, '2026-10-12 08:56:04', '2026-10-12 08:56:04', NULL, '10000910', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(911, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GRS ST NTR', '1', 'GEAR SET ST NTR', 'گراری سیٹ  NTR ST', NULL, '0', 0, '2026-10-12 08:56:46', '2026-10-12 08:56:46', NULL, '10000911', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(912, 4, '10', '1', NULL, 2, 1, 1, 'profile_only', 'GRS ST NTR D', '1', 'GEAR SET ST NTR (DIAMOND)', 'گراری سیٹ  D NTR ST', NULL, '0', 0, '2026-10-12 08:57:30', '2026-10-12 08:57:30', NULL, '10000912', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(913, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'GRS ST ZH', '1', 'GEAR SET ST ZH', 'گراری سیٹ  ZH ST', NULL, '0', 0, '2026-10-12 08:58:14', '2026-10-12 08:58:14', NULL, '10000913', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(914, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G K4100', '1', 'GENERATOR K4100', 'جنریٹر  K4100', NULL, '0', 0, '2026-10-12 09:03:34', '2026-10-12 09:03:34', NULL, '10000914', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(915, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G LR4105', '1', 'GENERATOR LR4105', 'جنریٹر  LR4105', NULL, '0', 0, '2026-10-12 09:04:20', '2026-10-12 09:04:20', NULL, '10000915', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(916, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 6105', '1', 'HEAD 6105', 'ھیڈ 6105', NULL, '0', 0, '2026-10-12 09:10:43', '2026-10-12 09:10:43', NULL, '10000916', NULL, '0', NULL, '6105', '8541-4300', 'Standard', '0', '0', '0', 1),
(917, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'HEAD 6HP NTR', '1', 'HEAD 6HP NTR PLAIN', 'ہیڈ  NTR 6HP پلین', NULL, '0', 0, '2026-10-12 09:12:14', '2026-10-12 09:12:14', NULL, '10000917', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(918, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 6HP O', '1', 'HEAD 6HP OLD', 'ھیڈ 6HP پرانا ماڈل', NULL, '0', 0, '2026-10-13 04:27:04', '2026-10-13 04:27:04', NULL, '10000918', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(919, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'HEAD 8HP NTR', '1', 'HEAD 8HP NTR', 'ھیڈ  NTR 8HP', NULL, '0', 0, '2026-10-13 04:28:15', '2026-10-13 04:28:15', NULL, '10000919', NULL, '0', NULL, '8HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(920, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD K4100', '1', 'HEAD K4100', 'ھیڈ K4100', NULL, '0', 0, '2026-10-13 04:31:08', '2026-10-13 04:31:08', NULL, '10000920', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(921, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD KM138 A', '1', 'HEAD KM138 A', 'ھیڈ A KM138', NULL, '0', 0, '2026-10-13 04:32:09', '2026-10-13 04:32:09', NULL, '10000921', NULL, '0', NULL, 'KM138', '8541-4300', 'Standard', '0', '0', '0', 1),
(922, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD KM148 HX', '1', 'HEAD KM148 HX', 'ھیڈ HX KM148', NULL, '0', 0, '2026-10-13 04:33:25', '2026-10-13 04:33:25', NULL, '10000922', NULL, '0', NULL, 'KM148', '8541-4300', 'Standard', '0', '0', '0', 1),
(923, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD KM160', '1', 'HEAD KM160', 'ھیڈ KM160', NULL, '0', 0, '2026-10-13 04:34:22', '2026-10-13 04:34:22', NULL, '10000923', NULL, '0', NULL, 'KM160', '8541-4300', 'Standard', '0', '0', '0', 1),
(924, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD KM186', '1', 'HEAD KM186', 'ھیڈ KM186', NULL, '0', 0, '2026-10-13 04:35:22', '2026-10-13 04:35:22', NULL, '10000924', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(925, 4, '9', '1', NULL, 23, 1, 1, 'profile_only', 'HEAD KM186 CKD', '1', 'HEAD KM186 CKD', 'ھیڈ CKD KM186', NULL, '0', 0, '2026-10-13 04:36:14', '2026-10-13 04:36:14', NULL, '10000925', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(926, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD LR4105', '1', 'HEAD LR4105', 'ھیڈ LR4105', NULL, '0', 0, '2026-10-13 04:37:06', '2026-10-13 04:37:06', NULL, '10000926', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(927, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD SD1110 CN', '1', 'HEAD SD1110 CHINA', 'ھیڈ SD1110 چائنہ', NULL, '0', 0, '2026-10-13 04:38:11', '2026-10-13 04:38:11', NULL, '10000927', NULL, '0', NULL, 'SD1110', '8541-4300', 'Standard', '0', '0', '0', 1),
(928, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD SD1120', '1', 'HEAD SD1120', 'ہیڈ SD1120', NULL, '0', 0, '2026-10-13 04:39:01', '2026-10-13 04:39:01', NULL, '10000928', NULL, '0', NULL, 'SD1120', '8541-4300', 'Standard', '0', '0', '0', 1),
(929, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD SD1125 A', '1', 'HEAD SD1125', 'ھیڈ SD1125', NULL, '0', 0, '2026-10-13 04:39:52', '2026-10-13 04:39:52', NULL, '10000929', NULL, '0', NULL, 'SD1125', '8541-4300', 'Standard', '0', '0', '0', 1),
(930, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD ZH4100 LN', '1', 'HEAD ZH4100 LONG NOZZAL', 'ھیڈ ZH4100 لمبی نوزل', NULL, '0', 0, '2026-10-13 04:43:38', '2026-10-13 04:43:38', NULL, '10000930', NULL, '0', NULL, 'ZH4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(931, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD ZS195', '1', 'HEAD ZS195', 'ھیڈ ZH195 لمبی نوزل', NULL, '0', 0, '2026-10-13 04:45:09', '2026-10-13 04:45:09', NULL, '10000931', NULL, '0', NULL, 'ZS195', '8541-4300', 'Standard', '0', '0', '0', 1),
(932, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV KM186', '1', 'GOVERNER KM186', 'گورنر KM186', NULL, '0', 0, '2026-10-13 04:54:48', '2026-10-13 04:54:48', NULL, '10000932', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(933, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'GOV ST NTR', '1', 'GOV ST NTR CHINA', 'گورنر  NTR ST چائنہ', NULL, '0', 0, '2026-10-13 04:57:06', '2026-10-13 04:57:06', NULL, '10000933', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(934, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GB DT', '1', 'GOVERNER BEARING DT', 'گورنر بیرنگ DT', NULL, '0', 0, '2026-10-13 04:58:21', '2026-10-13 04:58:21', NULL, '10000934', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(935, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV G K4100', '1', 'GOVERNER GEAR K4100', 'گورنر گراری K4100', NULL, '0', 0, '2026-10-13 04:59:18', '2026-10-13 04:59:18', NULL, '10000935', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(936, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV G LR4105', '1', 'GOVERNER GEAR LR4105', 'گورنر گراری LR4105', NULL, '0', 0, '2026-10-13 05:00:13', '2026-10-13 05:00:13', NULL, '10000936', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(937, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GP 6HP', '1', 'GOVERNER PIN 6HP', 'گورنر پن 6HP', NULL, '0', 0, '2026-10-13 05:01:14', '2026-10-13 05:01:14', NULL, '10000937', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(938, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV 10HP', '1', 'GOVERNER 10HP', 'گورنر 10HP چائنہ', NULL, '0', 0, '2026-10-13 05:03:15', '2026-10-13 05:03:15', NULL, '10000938', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(939, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV 16HP', '1', 'GOVERNER 16HP', 'گورنر 16HP چائنہ', NULL, '0', 0, '2026-10-13 05:05:00', '2026-10-13 05:05:00', NULL, '10000939', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(940, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV 24HP', '1', 'GOVERNER 24HP', 'گورنر 24HP چائنہ', NULL, '0', 0, '2026-10-13 05:06:28', '2026-10-13 05:06:28', NULL, '10000940', NULL, '0', NULL, '24HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(941, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV K4100', '1', 'GOVERNER K4100', 'گورنر K4100', NULL, '0', 0, '2026-10-13 05:07:22', '2026-10-13 05:07:22', NULL, '10000941', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(942, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV 4HP', '1', 'GOVERNER 4HP', 'گورنر 4HP چائنہ', NULL, '0', 0, '2026-10-13 05:08:23', '2026-10-13 05:08:23', NULL, '10000942', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(943, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV 6HP', '1', 'GOVERNER 6HP', 'گورنر 6HP چائنہ', NULL, '0', 0, '2026-10-13 05:09:36', '2026-10-13 05:09:36', NULL, '10000943', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(944, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV LD', '1', 'GOVERNER LD', 'گورنر LD چائنہ', NULL, '0', 0, '2026-10-13 05:11:50', '2026-10-13 05:11:50', NULL, '10000944', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(945, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV ST A', '1', 'GOVERNER ST A', 'گورنر ST چائنہ', NULL, '0', 0, '2026-10-13 05:13:01', '2026-10-13 05:13:01', NULL, '10000945', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(946, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV ST YF', '1', 'GOVERNER ST YF', 'گورنر  YF ST چائنہ', NULL, '0', 0, '2026-10-13 05:14:12', '2026-10-13 05:14:12', NULL, '10000946', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(947, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV ST Z', '1', 'GOVERNER ST', 'گورنر ST', NULL, '0', 0, '2026-10-13 06:04:37', '2026-10-13 06:04:37', NULL, '10000947', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(948, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV B DT', '1', 'GOVERNER BUSH DT', 'گورنر بش DT', NULL, '0', 0, '2026-10-13 06:06:11', '2026-10-13 06:06:11', NULL, '10000948', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(949, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV B KM138 C', '1', 'GOVERNER BUSH KM138 CHINA', 'گورنر بش KM138 چائنہ', NULL, '0', 0, '2026-10-13 06:07:31', '2026-10-13 06:07:31', NULL, '10000949', NULL, '0', NULL, 'KM138', '8541-4300', 'Standard', '0', '0', '0', 1);
INSERT INTO `products` (`id`, `branch_id`, `creater_id`, `category_id`, `sub_category_id`, `brand_id`, `is_part`, `is_assembled`, `completion_status`, `item_code`, `unit_id`, `item_name`, `item_name_urdu`, `color`, `price`, `alert_quantity`, `created_at`, `updated_at`, `deleted_at`, `barcode_path`, `initial_stock`, `wholesale_price`, `image`, `model`, `hs_code`, `pack_type`, `pack_qty`, `piece_per_pack`, `loose_piece`, `type_id`) VALUES
(950, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV B KM186 C', '1', 'GOVERNER BUSH KM186 CHINA', 'گورنر بش KM186 چائنہ', NULL, '0', 0, '2026-10-13 06:36:21', '2026-10-13 06:36:21', NULL, '10000950', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(951, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV B LD', '1', 'GOVERNER BUSH LD', 'گورنر بش LD', NULL, '0', 0, '2026-10-13 06:37:22', '2026-10-13 06:37:22', NULL, '10000951', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(952, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV B ST', '1', 'GOVERNER BUSH ST', 'گورنر بش ST', NULL, '0', 0, '2026-10-13 06:38:14', '2026-10-13 06:38:14', NULL, '10000952', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(953, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV B ST P', '1', 'GOVERNER BUSH 25HP BRONZE', 'گورنر بش 25HP پیتل والا', NULL, '0', 0, '2026-10-13 06:39:43', '2026-10-13 06:39:43', NULL, '10000953', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(954, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'GOV F ST L', '1', 'GOVERNER FLUNCH ST LOCAL', 'گورنر فلنچ ST لوکل', NULL, '0', 0, '2026-10-13 06:46:53', '2026-10-13 06:46:53', NULL, '10000954', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(955, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'GOV F ST NTR', '1', 'GOVERNER FLUNCH ST NTR', 'گورنر فلنچ NTR ST', NULL, '0', 0, '2026-10-13 06:51:46', '2026-10-13 06:51:46', NULL, '10000955', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(956, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'GOV F LD NTR', '1', 'GOVERNER FLUNCH 18LD NTR', 'گورنر فلنچ NTR 18LD', NULL, '0', 0, '2026-10-13 06:53:09', '2026-10-13 06:53:09', NULL, '10000956', NULL, '0', NULL, '18LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(957, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'GOV F KM138 NTR', '1', 'GOVERNER FLUNCH KM138 NTR', 'گورنر فلنچ NTR KM138', NULL, '0', 0, '2026-10-13 06:54:38', '2026-10-13 06:54:38', NULL, '10000957', NULL, '0', NULL, 'KM138', '8541-4300', 'Standard', '0', '0', '0', 1),
(958, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'GOV F ST D', '1', 'GOVERNER FLUNCH ST DAGI', 'گورنر فلنچ ST دیگی', NULL, '0', 0, '2026-10-13 06:56:31', '2026-10-13 06:56:31', NULL, '10000958', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(959, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV G DT FT', '1', 'GOVERNER GEAR DT FT', 'گورنر گراری FT DT کالی', NULL, '0', 0, '2026-10-13 06:58:09', '2026-10-13 06:58:09', NULL, '10000959', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(960, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'GOV G KM138', '1', 'GOVERNER GEAR KM138 FT WHITE', 'گورنر گراری KM138 FT سفید', NULL, '0', 0, '2026-10-13 06:59:37', '2026-10-13 06:59:37', NULL, '10000960', NULL, '0', NULL, 'KM138', '8541-4300', 'Standard', '0', '0', '0', 1),
(961, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G 12HP KH', '1', 'GHORI 12HP (KHALI)', 'گھوڑی خالی  12HP', NULL, '0', 0, '2026-10-13 08:31:51', '2026-10-13 08:31:51', NULL, '10000961', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(962, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G 16HP KH', '1', 'GHORI 16HP (KHALI)', 'گھوڑی خالی  16HP', NULL, '0', 0, '2026-10-13 08:33:39', '2026-10-13 08:33:39', NULL, '10000962', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(963, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G 18HP KH', '1', 'GHORI 18HP (KHALI)', 'گھوڑی خالی  18HP', NULL, '0', 0, '2026-10-13 08:35:03', '2026-10-13 08:35:03', NULL, '10000963', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(964, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G 295 KH', '1', 'GHORI 295 (KHALI)', 'گھوڑی خالی  295', NULL, '0', 0, '2026-10-13 08:36:44', '2026-10-13 08:36:44', NULL, '10000964', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(965, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G DT KH', '1', 'GHORI DT (KHALI)', 'گھوڑی خالی  DT', NULL, '0', 0, '2026-10-13 08:38:40', '2026-10-13 08:38:40', NULL, '10000965', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(966, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'V SEAL K4100', '1', 'VALVE SEAL K4100', 'وال سیل K4100', NULL, '0', 0, '2026-10-13 08:39:20', '2026-10-13 08:39:20', NULL, '10000965', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(967, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G K4100 KH', '1', 'GHORI K4100 (KHALI)', 'گھوڑی خالی  K4100', NULL, '0', 0, '2026-10-13 08:39:27', '2026-10-13 08:39:27', NULL, '10000966', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(968, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'V SEAL LR4105', '1', 'VALVE SEAL LR4105', 'وال سیل LR4105', NULL, '0', 0, '2026-10-13 08:43:21', '2026-10-13 08:43:21', NULL, '10000968', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(969, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G LD KH', '1', 'GHORI LD (KHALI)', 'گھوڑی خالی  LD', NULL, '0', 0, '2026-10-13 08:45:05', '2026-10-13 08:45:05', NULL, '10000968', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(970, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G 6HP KH', '1', 'GHORI 6HP (KHALI)', 'گھوڑی خالی  R175', NULL, '0', 0, '2026-10-13 08:45:45', '2026-10-13 08:45:45', NULL, '10000970', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(971, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H 10HP', '1', 'HANDEL 10HP', 'ہینڈل 10HP', NULL, '0', 0, '2026-10-13 08:46:22', '2026-10-13 08:46:22', NULL, '10000969', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(972, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G SD1120 KH', '1', 'GHORI SD1120 (KHALI)', 'گھوڑی خالی  SD1120', NULL, '0', 0, '2026-10-13 08:47:48', '2026-10-13 08:47:48', NULL, '10000972', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(973, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H 4HP', '1', 'HANDLE 4HP', 'ہینڈل 4HP', NULL, '0', 0, '2026-10-13 08:48:07', '2026-10-13 08:48:07', NULL, '10000972', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(974, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'G KM148 KH', '1', 'GHORI KM148 (KHALI)', 'گھوڑی خالی  KM148', NULL, '0', 0, '2026-10-13 08:48:37', '2026-10-13 08:48:37', NULL, '10000973', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(975, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 10HP', '1', 'GHORI SET 10HP CHINA', 'گھوڑی سیٹ چا ئینہ  10HP', NULL, '0', 0, '2026-10-13 08:55:57', '2026-10-13 08:55:57', NULL, '10000975', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(976, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H 4HP NM', '1', 'HANDLE 4HP NEW MODEL', 'ہینڈل 4HP نیو ماڈل', NULL, '0', 0, '2026-10-13 08:57:20', '2026-10-13 08:57:20', NULL, '10000976', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(977, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H 6HP', '1', 'HANDLE 6HP', 'ھینڈل 6HP', NULL, '0', 0, '2026-10-13 08:58:23', '2026-10-13 08:58:23', NULL, '10000977', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(978, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H LD NTR', '1', 'HANDLE LD NTR BEARING', 'ہینڈل NTR LD بیرنگ والا', NULL, '0', 0, '2026-10-13 08:59:33', '2026-10-13 08:59:33', NULL, '10000978', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(979, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 10HP S', '1', 'GHORI SET 10HP (STEEL)', 'گھوڑی سیٹ سٹیل چا ئینہ  10HP', NULL, '0', 0, '2026-10-13 09:00:29', '2026-10-13 09:00:29', NULL, '10000976', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(980, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H ST P', '1', 'HANDLE ST PIN', 'ہینڈل ST پن', NULL, '0', 0, '2026-10-13 09:00:34', '2026-10-13 09:00:34', NULL, '10000979', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(981, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 12HP', '1', 'GHORI SET 12HP CHINA', 'گھوڑی سیٹ چا ئینہ  12HP', NULL, '0', 0, '2026-10-13 09:01:37', '2026-10-13 09:01:37', NULL, '10000981', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(982, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HANDLE ST', '1', 'HANDLE ST', 'ہینڈل ST', NULL, '0', 0, '2026-10-13 09:01:44', '2026-10-13 09:01:44', NULL, '10000981', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(983, 4, '10', '1', NULL, 15, 1, 1, 'profile_only', 'GS 12HP LF', '1', 'GHORI SET 12HP LF', 'گھوڑی سیٹ   LF 12HP', NULL, '0', 0, '2026-10-13 09:02:42', '2026-10-13 09:02:42', NULL, '10000983', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(984, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HB 16HP', '1', 'HANDLE BUSH 16HP', 'ہینڈل بش 16HP', NULL, '0', 0, '2026-10-13 09:06:54', '2026-10-13 09:06:54', NULL, '10000984', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(985, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HB 4HP', '1', 'HANDLE BUSH 4HP', 'ہینڈل بش 4HP', NULL, '0', 0, '2026-10-13 09:07:53', '2026-10-13 09:07:53', NULL, '10000985', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(986, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HB 4HP N', '1', 'HANDLE BUSH 4HP NEW', 'ہینڈل بش 4HP نیو', NULL, '0', 0, '2026-10-13 09:08:57', '2026-10-13 09:08:57', NULL, '10000986', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(987, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GS 12HP NTR', '1', 'GHORI SET 12HP NTR', 'گھوڑی سیٹ  NTR 12HP', NULL, '0', 0, '2026-10-13 09:09:11', '2026-10-13 09:09:11', NULL, '10000986', NULL, '0', NULL, '12HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(988, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HB LD B', '1', 'HANDLE BUSH LD LONG', 'ہینڈل بش LD لمبا', NULL, '0', 0, '2026-10-13 09:10:01', '2026-10-13 09:10:01', NULL, '10000987', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(989, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 16HP', '1', 'GHORI SET16HP CHINA', 'گھوڑی سیٹ چا ئینہ  16HP', NULL, '0', 0, '2026-10-13 09:11:03', '2026-10-13 09:11:03', NULL, '10000988', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(990, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HB LS D', '1', 'HANDLE BUSH LD SMALL', 'ہینڈل بش LD چھوٹا', NULL, '0', 0, '2026-10-13 09:11:13', '2026-10-13 09:11:13', NULL, '10000989', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(991, 4, '10', '1', NULL, 15, 1, 1, 'profile_only', 'GS 16HP LF', '1', 'GHORI SET 16HP LF', 'گھوڑی سیٹ  LF 16HP', NULL, '0', 0, '2026-10-13 09:11:56', '2026-10-13 09:11:56', NULL, '10000991', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(992, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GS 16HP NTR', '1', 'GHORI SET 16HP NTR', 'گھوڑی سیٹ  NTR 16HP', NULL, '0', 0, '2026-10-13 09:12:51', '2026-10-13 09:12:51', NULL, '10000992', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(993, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HG 4HP L', '1', 'HANDLE GEAR 4HP LONG', 'ہینڈل گراری 4HP لمبی', NULL, '0', 0, '2026-10-13 09:15:42', '2026-10-13 09:15:42', NULL, '10000993', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(994, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HG KM186', '1', 'HANDLE GEAR KM186', 'ہینڈل گراری KM186', NULL, '0', 0, '2026-10-13 09:16:33', '2026-10-13 09:16:33', NULL, '10000994', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(995, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HS LD 35*58*10', '1', 'HANDLE SEAL LD 35*58*10', 'ہینڈل سیل 10*58*35', NULL, '0', 0, '2026-10-13 09:18:28', '2026-10-13 09:18:28', NULL, '10000995', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(996, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HS LR4105', '1', 'HANDLE SEAL LR4105', 'ہینڈل سیل LR4105', NULL, '0', 0, '2026-10-13 09:19:26', '2026-10-13 09:19:26', NULL, '10000996', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(997, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'HS ST NTR', '1', 'HANDLE SEAL ST NTR', 'ہینڈل سیل NTR ST', NULL, '0', 0, '2026-10-13 09:20:18', '2026-10-13 09:20:18', NULL, '10000997', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(998, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H SHAFT 10HP', '1', 'HANDLE SHAFT 10HP', 'ہینڈل شافٹ 10HP', NULL, '0', 0, '2026-10-13 09:21:15', '2026-10-13 09:21:15', NULL, '10000998', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(999, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H SHAFT 4HP', '1', 'HANDLE SHAFT 4HP', 'ہینڈل شافٹ 4HP', NULL, '0', 0, '2026-10-13 09:22:16', '2026-10-13 09:22:16', NULL, '10000999', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1000, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H SHAFT LD', '1', 'HANDLE SHAFT 20LD', 'ہینڈل شافٹ 20LD', NULL, '0', 0, '2026-10-13 09:23:13', '2026-10-13 09:23:13', NULL, '10001000', NULL, '0', NULL, '20LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1001, 4, '7', '1', '3', 21, 1, 0, 'profile_only', 'H SHAFT ST', '1', 'HANDLE SHAFT ST', 'ہینڈل شافٹ چائینہ ST', NULL, '0', 0, '2026-10-13 09:24:10', '2026-10-13 10:07:24', NULL, '10001001', '0', '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1002, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 18DT', '1', 'GHORI SET 18DT CHINA', 'گھوڑی سیٹ چا ئینہ  18DT', NULL, '0', 0, '2026-10-14 05:01:14', '2026-10-14 05:01:14', NULL, '10001002', NULL, '0', NULL, '18DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(1003, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 18HP', '1', 'GHORI SET 18HP CHINA', 'گھوڑی سیٹ چا ئینہ  18HP', NULL, '0', 0, '2026-10-14 05:02:22', '2026-10-14 05:02:22', NULL, '10001003', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1004, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GS 18HP NTR', '1', 'GHORI SET 18HP NTR', 'گھوڑی سیٹ  NTR 18HP', NULL, '0', 0, '2026-10-14 05:03:32', '2026-10-14 05:03:32', NULL, '10001004', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1005, 4, '10', '1', NULL, 15, 1, 1, 'profile_only', 'GS 18HP LF', '1', 'GHORI SET 18HP LF', 'گھوڑی سیٹ  LF 18HP', NULL, '0', 0, '2026-10-14 05:04:34', '2026-10-14 05:04:34', NULL, '10001005', NULL, '0', NULL, '18HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1006, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 20LD', '1', 'GHORI SET 20LD CHINA', 'گھوڑی سیٹ چا ئینہ  20LD', NULL, '0', 0, '2026-10-14 05:05:27', '2026-10-14 05:05:27', NULL, '10001006', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(1007, 4, '10', '1', NULL, 15, 1, 1, 'profile_only', 'GS 20LD LF', '1', 'GHORI SET 20LD LF', 'گھوڑی سیٹ  LF 20LD', NULL, '0', 0, '2026-10-14 05:06:32', '2026-10-14 05:06:32', NULL, '10001007', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(1008, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GS 20LD NTR', '1', 'GHORI SET 20LD NTR', 'گھوڑی سیٹ  NTR 20LD', NULL, '0', 0, '2026-10-14 05:07:42', '2026-10-14 05:07:42', NULL, '10001008', NULL, '0', NULL, '20LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(1009, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 2100', '1', 'GHORI SET 2100 CHINA', 'گھوڑی سیٹ چا ئینہ  2100', NULL, '0', 0, '2026-10-14 05:08:27', '2026-10-14 05:08:27', NULL, '10001009', NULL, '0', NULL, '2100', '8409-9999', 'Standard', '0', '0', '0', 1),
(1010, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 24HP', '1', 'GHORI SET 24HP CHINA', 'گھوڑی سیٹ چا ئینہ  2105', NULL, '0', 0, '2026-10-14 05:09:25', '2026-10-14 05:09:25', NULL, '10001010', NULL, '0', NULL, '24HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1011, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 295', '1', 'GHORI SET 295 CHINA', 'گھوڑی سیٹ چا ئینہ  295', NULL, '0', 0, '2026-10-14 05:10:15', '2026-10-14 05:10:15', NULL, '10001011', NULL, '0', NULL, '295', '8409-9999', 'Standard', '0', '0', '0', 1),
(1012, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 4HP', '1', 'GHORI SET 4HP CHINA', 'گھوڑی سیٹ چا ئینہ  4HP', NULL, '0', 0, '2026-10-14 05:11:06', '2026-10-14 05:11:06', NULL, '10001012', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1013, 4, '10', '1', NULL, 23, 1, 1, 'profile_only', 'GS 4HP CKD', '1', 'GHORI SET 4HP CKD', 'گھوڑی سیٹ چا ئینہ  CKD 4HP', NULL, '0', 0, '2026-10-14 05:12:11', '2026-10-14 05:12:11', NULL, '10001013', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1014, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 4HP S', '1', 'GHORI SET 4HP (STEEL)', 'گھوڑی سیٹ سٹیل چا ئینہ 4HP', NULL, '0', 0, '2026-10-14 05:13:19', '2026-10-14 05:13:19', NULL, '10001014', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1015, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 5HP', '1', 'GHORI SET 5HP CHINA', 'گھوڑی سیٹ چا ئینہ  R175-II', NULL, '0', 0, '2026-10-14 05:14:03', '2026-10-14 05:14:03', NULL, '10001015', NULL, '0', NULL, '5HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1016, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GS 6HP NTR', '1', 'GHORI SET 6HP NTR', 'گھوڑی سیٹ  NTR R175', NULL, '0', 0, '2026-10-14 05:15:09', '2026-10-14 05:15:09', NULL, '10001016', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1017, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS 6HP', '1', 'GHORI SET 6HP CHINA', 'گھوڑی سیٹ چا ئینہ  R175', NULL, '0', 0, '2026-10-14 05:15:47', '2026-10-14 05:15:47', NULL, '10001017', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1018, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS K4100', '1', 'GHORI SET K4100 CHINA', 'گھوڑی سیٹ چا ئینہ K4100', NULL, '0', 0, '2026-10-14 05:16:44', '2026-10-14 05:16:44', NULL, '10001018', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(1019, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS LR4105', '1', 'GHORI SET LR4105 CHINA', 'گھوڑی سیٹ چا ئینہ  LR4105', NULL, '0', 0, '2026-10-14 05:17:55', '2026-10-14 05:17:55', NULL, '10001019', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(1020, 4, '10', '1', NULL, 15, 1, 1, 'profile_only', 'GS KM148 LF', '1', 'GHORI SET KM148 LF', 'گھوڑی سیٹ  LF KM148', NULL, '0', 0, '2026-10-14 05:18:45', '2026-10-14 05:18:45', NULL, '10001020', NULL, '0', NULL, 'KM148', '8409-9999', 'Standard', '0', '0', '0', 1),
(1021, 4, '10', '1', NULL, 15, 1, 1, 'profile_only', 'GS KM186 LF', '1', 'GHORI SET KM186 LF', 'گھوڑی سیٹ  LF KM186', NULL, '0', 0, '2026-10-14 05:23:09', '2026-10-14 05:23:09', NULL, '10001021', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(1022, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GS KM186 NTR', '1', 'GHORI SET KM186 NTR', 'گھوڑی سیٹ  NTR KM186', NULL, '0', 0, '2026-10-14 05:23:59', '2026-10-14 05:23:59', NULL, '10001022', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(1023, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GS SD1120', '1', 'GHORI SET SD1120 CHINA', 'گھوڑی سیٹ چا ئینہ  SD1120', NULL, '0', 0, '2026-10-14 05:24:43', '2026-10-14 05:24:43', NULL, '10001023', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(1024, 4, '10', '1', NULL, 15, 1, 1, 'profile_only', 'GS SD1120 LF', '1', 'GHORI SET SD1120 LF', 'گھوڑی سیٹ  LF SD1120', NULL, '0', 0, '2026-10-14 05:25:31', '2026-10-14 05:25:31', NULL, '10001024', NULL, '0', NULL, 'SD1120', '8409-9999', 'Standard', '0', '0', '0', 1),
(1025, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GST 10HP', '1', 'GHORI STUD 10HP CHINA', 'گھوڑی اسٹیڈ چائینہ 10HP', NULL, '0', 0, '2026-10-14 05:27:11', '2026-10-14 05:27:11', NULL, '10001025', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1026, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GST 16HP', '1', 'GHORI STUD 16HP CHINA', 'گھوڑی اسٹیڈ چائینہ 16HP', NULL, '0', 0, '2026-10-14 05:27:55', '2026-10-14 05:27:55', NULL, '10001026', NULL, '0', NULL, '16HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1027, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GST 4HP', '1', 'GHORI STUD 4HP CHINA', 'گھوڑی اسٹیڈ چائینہ 4HP', NULL, '0', 0, '2026-10-14 05:28:47', '2026-10-14 05:28:47', NULL, '10001027', NULL, '0', NULL, '4HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1028, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GST 6HP', '1', 'GHORI STUD 6HP CHINA', 'گھوڑی اسٹیڈ چائینہ R175', NULL, '0', 0, '2026-10-14 05:29:43', '2026-10-14 05:29:43', NULL, '10001028', NULL, '0', NULL, '6HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1029, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GST KM186', '1', 'GHORI STUD KM186 CHINA', 'گھوڑی اسٹیڈ چائینہ KM186', NULL, '0', 0, '2026-10-14 05:30:22', '2026-10-14 05:30:22', NULL, '10001029', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(1030, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GST LD', '1', 'GHORI STUD LD CHINA', 'گھوڑی اسٹیڈ چائینہ LD', NULL, '0', 0, '2026-10-14 05:31:06', '2026-10-14 05:31:06', NULL, '10001030', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(1031, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'GOV G KM138 FT BL', '1', 'GOVERNER GEAR KM138 FT (BLACK)', 'گورنر گراری بلیک  FT KM138', NULL, '0', 0, '2026-10-14 05:33:49', '2026-10-14 05:33:49', NULL, '10001031', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(1032, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H 6HP NTR', '1', 'HANDLE 6HP BEARING', 'ہینڈل 6HP بیرنگ', NULL, '0', 0, '2026-10-14 05:34:46', '2026-10-14 05:34:46', NULL, '10001031', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1033, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H KM186', '1', 'HANDLE KM186', 'ہینڈل KM186', NULL, '0', 0, '2026-10-14 05:35:42', '2026-10-14 05:35:42', NULL, '10001033', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1034, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H LD', '1', 'HANDLE LD CHINA', 'ہینڈل LD چائنہ', NULL, '0', 0, '2026-10-14 05:37:17', '2026-10-14 05:37:17', NULL, '10001034', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1035, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H ST', '1', 'HANDLE ST SERIA', 'ہینڈل SERIA    ST', NULL, '0', 0, '2026-10-14 05:38:32', '2026-10-14 05:38:32', NULL, '10001035', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1036, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H ST NTR', '1', 'HANDLE ST NTR BEARING', 'ہینڈل NTR ST  بیرنگ', NULL, '0', 0, '2026-10-14 05:39:43', '2026-10-14 05:39:43', NULL, '10001036', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1037, 4, '9', '1', NULL, 26, 1, 1, 'profile_only', 'HANDLE ST JS', '1', 'HANDLE ST JS', 'ہینڈل JS ST', NULL, '0', 0, '2026-10-14 05:41:53', '2026-10-14 05:41:53', NULL, '10001037', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1038, 4, '9', '1', NULL, 34, 1, 1, 'profile_only', 'HANDLE ST JSD', '1', 'HANDLE ST JSD', 'ہینڈل JSD ST', NULL, '0', 0, '2026-10-14 05:43:28', '2026-10-14 05:43:28', NULL, '10001038', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1039, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HG LD FT', '1', 'HANDLE GEAR 20LD FT', 'ہینڈل گراری FT LD', NULL, '0', 0, '2026-10-14 05:45:02', '2026-10-14 05:45:02', NULL, '10001039', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1040, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HS 30*45*10', '1', 'HANDLE SEAL 30*45*10 TKS', 'ہینڈل سیل TKS 30*45*10', NULL, '0', 0, '2026-10-14 05:46:21', '2026-10-14 05:46:21', NULL, '10001040', NULL, '0', NULL, 'TKS', '8541-4300', 'Standard', '0', '0', '0', 1),
(1041, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HB 6HP', '1', 'HANDLE BUSH 6HP', 'ہینڈل بش  6HP', NULL, '0', 0, '2026-10-14 05:47:46', '2026-10-14 05:47:46', NULL, '10001041', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1042, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HB DT', '1', 'HANDLE BUSH DT', 'ہینڈل بش DT', NULL, '0', 0, '2026-10-14 05:48:50', '2026-10-14 05:48:50', NULL, '10001042', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1043, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HG 4HP S', '1', 'HANDLE GEAR 4HP SMALL', 'ہینڈل گراری 4HP چھوٹی', NULL, '0', 0, '2026-10-14 05:49:51', '2026-10-14 05:49:51', NULL, '10001043', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1044, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HG LD ZH', '1', 'HANDLE GEAR LD ZH', 'ہینڈل گراری ZH LD', NULL, '0', 0, '2026-10-14 05:50:52', '2026-10-14 05:50:52', NULL, '10001044', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1045, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HG ST FT', '1', 'HANDLE GEAR ST FT', 'ہینڈل گراری FT ST', NULL, '0', 0, '2026-10-14 05:52:19', '2026-10-14 05:52:19', NULL, '10001045', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1046, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HG ST ZH', '1', 'HANDLE GEAR ST ZH', 'ہینڈل گراری ZH ST', NULL, '0', 0, '2026-10-14 05:53:26', '2026-10-14 05:53:26', NULL, '10001046', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1047, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HGS 4HP', '1', 'HANDLE GEAR SET 4HP', 'ہینڈل گراری سیٹ 4HP', NULL, '0', 0, '2026-10-14 05:54:33', '2026-10-14 05:54:33', NULL, '10001047', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1048, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HS DT 35*60*12', '1', 'HANDLE SEAL ST 35*60*12', 'ہینڈل سیل  12*60*35 DT', NULL, '0', 0, '2026-10-14 05:57:23', '2026-10-14 05:57:23', NULL, '10001048', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1049, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HS LD 35*58*12', '1', 'HANDLE SEAL 35*58*12', 'ہینڈل سیل 12*58*35', NULL, '0', 0, '2026-10-14 05:59:44', '2026-10-14 05:59:44', NULL, '10001049', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1050, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'HS LD NTR', '1', 'HANDLE SEAL LD NTR 35*58*10', 'ہینڈل سیل  10*58*35 NTR LD', NULL, '0', 0, '2026-10-14 06:04:46', '2026-10-14 06:04:46', NULL, '10001050', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1051, 4, '9', '1', NULL, 18, 1, 1, 'profile_only', 'HS LD XT', '1', 'HANDLE SEAL LD XT 35*58*10', 'ہینڈل سیل 10*58*35 XT LD', NULL, '0', 0, '2026-10-14 06:07:54', '2026-10-14 06:07:54', NULL, '10001051', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1052, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H SHAFT 6HP', '1', 'HANDLE SHAFT 6HP', 'ہینڈل شافٹ 6HP', NULL, '0', 0, '2026-10-14 06:09:01', '2026-10-14 06:09:01', NULL, '10001052', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1053, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WB DT L', '1', 'WATER BODY DT LOCAL', 'واٹر باڈی DT لوکل', NULL, '0', 0, '2026-10-14 06:10:08', '2026-10-14 06:10:08', NULL, '10001053', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1054, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WB KM186 L', '1', 'WATER BODY KM186 LOCAL', 'واٹر باڈی KM186 لوکل', NULL, '0', 0, '2026-10-14 06:11:08', '2026-10-14 06:11:08', NULL, '10001054', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1055, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WB LD L', '1', 'WATER BODY LD LOCAL', 'واٹر باڈی LD لوکل', NULL, '0', 0, '2026-10-14 06:12:08', '2026-10-14 06:12:08', NULL, '10001055', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1056, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WB ST L', '1', 'WATER BODY ST LOCAL', 'واٹر باڈی ST لوکل', NULL, '0', 0, '2026-10-14 06:13:05', '2026-10-14 06:13:05', NULL, '10001056', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1057, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'HEAD 10HP NTR', '1', 'HEAD 10HP NTR', 'ہیڈ NTR 10HP', NULL, '0', 0, '2026-10-14 06:14:34', '2026-10-14 06:14:34', NULL, '10001057', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1058, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 12DT A', '1', 'HEAD 12DT A', 'ہیڈ A 12DT', NULL, '0', 0, '2026-10-14 06:15:30', '2026-10-14 06:15:30', NULL, '10001058', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1059, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 12DT HX', '1', 'HEAD 12DT HX', 'ہیڈ HX 12DT', NULL, '0', 0, '2026-10-14 06:16:38', '2026-10-14 06:16:38', NULL, '10001059', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1060, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 12HP HX', '1', 'HEAD 12HP HX', 'ہیڈ HX 12HP', NULL, '0', 0, '2026-10-14 06:17:42', '2026-10-14 06:17:42', NULL, '10001060', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1061, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 12HP K', '1', 'HEAD 12HP KHAKHI PACK', 'ہیڈ خاکی ڈبہ 12HP', NULL, '0', 0, '2026-10-14 06:18:48', '2026-10-14 06:18:48', NULL, '10001061', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1062, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'HAED 12HP NTR C', '1', 'HEAD 12HP NTR COMPLETE', 'ہیڈ  NTR 12HP مکمل', NULL, '0', 0, '2026-10-14 06:20:09', '2026-10-14 06:20:09', NULL, '10001062', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1063, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 16DT LM', '1', 'HEAD 16DT LONG NOZZLE', 'ہیڈ 16DT لمبی نوزل', NULL, '0', 0, '2026-10-14 06:23:49', '2026-10-14 06:23:49', NULL, '10001063', NULL, '0', NULL, '16DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1064, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HEAD 16HP COMPLETE', '1', 'HEAD 16HP KHAKHI PACK COMPLETE', 'ہیڈ مکمل خاکی ڈبہ 16HP', NULL, '0', 0, '2026-10-14 06:25:25', '2026-10-14 06:25:25', NULL, '10001064', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1065, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HN 16HP C', '1', 'HEAD NUT 16HP CHINA', 'ہیڈ نٹ 16HP چائنہ', NULL, '0', 0, '2026-10-14 06:26:59', '2026-10-14 06:26:59', NULL, '10001065', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1066, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HN 6HP', '1', 'HEAD NUT R175', 'ہیڈ نٹ R175', NULL, '0', 0, '2026-10-14 06:28:10', '2026-10-14 06:28:10', NULL, '10001066', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1067, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HP 4HP', '1', 'HEAD PLATE 4HP', 'ہیڈ پلیٹ 4HP', NULL, '0', 0, '2026-10-14 06:29:19', '2026-10-14 06:29:19', NULL, '10001067', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1068, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HS ST', '1', 'HEAD SEAL ST 25*42*10', 'ہیڈ سیل   10*42*25 ST', NULL, '0', 0, '2026-10-14 06:39:53', '2026-10-14 06:39:53', NULL, '10001068', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1069, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H  SEAT 10HP NTR', '1', 'HEAD SEAT 10HP NTR', 'ہیڈ سیٹ NTR 10HP', NULL, '0', 0, '2026-10-14 06:41:14', '2026-10-14 06:41:14', NULL, '10001069', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1070, 4, '9', '1', NULL, 17, 1, 1, 'profile_only', 'H SEAT 12HP R', '1', 'HEAD SEAT 12HP RABBIT', 'ہیڈ سیٹ RABBIT 12HP', NULL, '0', 0, '2026-10-14 06:42:22', '2026-10-14 06:42:22', NULL, '10001070', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1071, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'H SEAT 16HP L', '1', 'HEAD SEAT 16HP LOCAL', 'ہیڈ سیٹ 16HP لوکل', NULL, '0', 0, '2026-10-14 06:46:47', '2026-10-14 06:46:47', NULL, '10001071', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1072, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H SEAT 16HP NTR', '1', 'HEAD SEAT 16HP NTR', 'ہیڈ سیٹ NTR 16HP', NULL, '0', 0, '2026-10-14 06:47:58', '2026-10-14 06:47:58', NULL, '10001072', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1073, 4, '9', '1', NULL, 17, 1, 1, 'profile_only', 'H SEAT 16HP R', '1', 'HEAD SEAT 16HP RABBIT', 'ہیڈ سیٹ RABBIT 16HP', NULL, '0', 0, '2026-10-14 06:49:19', '2026-10-14 06:49:19', NULL, '10001073', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1074, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H SEAT 18HP NTR', '1', 'HEAD SEAT 18HP NTR', 'ہیڈ سیٹ NTR 18HP', NULL, '0', 0, '2026-10-14 06:50:24', '2026-10-14 06:50:24', NULL, '10001074', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1075, 4, '9', '1', NULL, 17, 1, 1, 'profile_only', 'H SEAT 18HP R', '1', 'HEAD SEAT 18HP RABBIT', 'ہیڈ سیٹ RABBIT 18HP', NULL, '0', 0, '2026-10-14 06:51:31', '2026-10-14 06:51:31', NULL, '10001075', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1076, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'H SEAT 20HP L', '1', 'HEAD SEAT 20HP LOCAL', 'ہیڈ سیٹ لوکل 20HP', NULL, '0', 0, '2026-10-14 06:54:27', '2026-10-14 06:54:27', NULL, '10001076', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1077, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H SEAT 20HP NTR', '1', 'HEAD SEAT 20HP NTR', 'ہیڈ سیٹ NTR 20HP', NULL, '0', 0, '2026-10-14 06:56:23', '2026-10-14 06:56:23', NULL, '10001077', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1078, 4, '9', '1', NULL, 17, 1, 1, 'profile_only', 'H SEAT 20HP R', '1', 'HEAD SEAT 20HP RABBIT', 'ہیڈ سیٹ RABBIT 20HP', NULL, '0', 0, '2026-10-14 06:57:16', '2026-10-14 06:57:16', NULL, '10001078', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1079, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H SEAT 4HP NTR', '1', 'HEAD SEAT 4HP NTR', 'ہیڈ سیٹ NTR 4HP', NULL, '0', 0, '2026-10-14 06:58:13', '2026-10-14 06:58:13', NULL, '10001079', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1080, 4, '9', '1', NULL, 17, 1, 1, 'profile_only', 'H SEAT 4HP R', '1', 'HEAD SEAT 4HP RABBIT', 'ہیڈ سیٹ RABBIT 4HP', NULL, '0', 0, '2026-10-14 06:59:21', '2026-10-14 06:59:21', NULL, '10001080', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1081, 4, '9', '1', '3', 1, 1, 0, 'profile_only', 'H SEAT 5HP NTR', '1', 'HEAD SEAT R175-II NTR', 'ہیڈ سیٹ NTR 5HP', NULL, '0', 0, '2026-10-14 07:00:34', '2026-10-14 07:01:40', NULL, '10001081', '0', '0', NULL, '5HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1082, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H SEAT 6HP NTR', '1', 'HEAD SEAT 6HP NTR', 'ہیڈ سیٹ NTR 6HP', NULL, '0', 0, '2026-10-14 07:02:44', '2026-10-14 07:02:44', NULL, '10001082', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1083, 4, '9', '1', NULL, 17, 1, 1, 'profile_only', 'H SEAT 6HP R', '1', 'HEAD SEAT 6HP RABBIT', 'ہیڈ سیٹ RABBIT 6HP', NULL, '0', 0, '2026-10-14 07:03:48', '2026-10-14 07:03:48', NULL, '10001083', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1084, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H SEAT 8HP NTR', '1', 'HEAD SEAT 8HP NTR', 'ہیڈ سیٹ NTR 8HP', NULL, '0', 0, '2026-10-14 07:06:34', '2026-10-14 07:06:34', NULL, '10001084', NULL, '0', NULL, '8HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1085, 4, '9', '1', NULL, 17, 1, 1, 'profile_only', 'H SEAT 8HP R', '1', 'HEAD SEAT 8HP RABBIT', 'ہیڈ سیٹ  RABBIT 8HP', NULL, '0', 0, '2026-10-14 07:07:47', '2026-10-14 07:07:47', NULL, '10001085', NULL, '0', NULL, '8HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1086, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H SEAT KM148 NTR', '1', 'HEAD SEAT KM148 NTR', 'ہیڈ سیٹ NTR KM148', NULL, '0', 0, '2026-10-14 07:08:50', '2026-10-14 07:08:50', NULL, '10001086', NULL, '0', NULL, 'KM148', '8541-4300', 'Standard', '0', '0', '0', 1),
(1087, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H SEAT KM160', '1', 'HEAD SEAT KM160', 'ہیڈ سیٹ KM160', NULL, '0', 0, '2026-10-14 07:12:54', '2026-10-14 07:12:54', NULL, '10001087', NULL, '0', NULL, 'KM160', '8541-4300', 'Standard', '0', '0', '0', 1),
(1088, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H SEAT KM186', '1', 'HEAD SEAT KM186', 'ہیڈ سیٹ KM186', NULL, '0', 0, '2026-10-14 07:13:51', '2026-10-14 07:13:51', NULL, '10001088', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1089, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H SEAT SD1120', '1', 'HEAD SEAT SD1120', 'ہیڈ سیٹ SD1120', NULL, '0', 0, '2026-10-14 07:14:47', '2026-10-14 07:14:47', NULL, '10001089', NULL, '0', NULL, 'SD1120', '8541-4300', 'Standard', '0', '0', '0', 1),
(1090, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'H SEAT SD1125 NTR', '1', 'HEAD SEAT SD1125  NTR', 'ہیڈ سیٹ NTR SD1125', NULL, '0', 0, '2026-10-14 07:15:42', '2026-10-14 07:15:42', NULL, '10001090', NULL, '0', NULL, 'SD1125', '8541-4300', 'Standard', '0', '0', '0', 1),
(1091, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H STUD 10HP', '1', 'HEAD STUD 10HP', 'ہیڈ سٹڈ 10HP', NULL, '0', 0, '2026-10-14 07:23:27', '2026-10-14 07:23:27', NULL, '10001091', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1092, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'GOV G KM138 ZH', '1', 'GOVERNER GEAR KM138 ZH', 'گورنر گراری  ZH  KM138', NULL, '0', 0, '2026-10-14 08:19:28', '2026-10-14 08:19:28', NULL, '10001092', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(1093, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GOV G KM186', '1', 'GOVERNER GEAR KM186', 'گورنر گراری چائینہ  KM186', NULL, '0', 0, '2026-10-14 08:21:17', '2026-10-14 08:21:17', NULL, '10001093', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(1094, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'GOV LD FT BL', '1', 'GOVERNER GEAR LD FT (BLACK)', 'گورنر گراری بلیک  FT LD', NULL, '0', 0, '2026-10-14 08:22:44', '2026-10-14 08:22:44', NULL, '10001094', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(1095, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'GOV G LD ZH', '1', 'GOVERNER GEAR LD ZH', 'گورنر گراری  ZH LD', NULL, '0', 0, '2026-10-14 08:23:47', '2026-10-14 08:23:47', NULL, '10001095', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(1096, 4, '10', '1', NULL, 14, 1, 1, 'profile_only', 'GOV G ST FT BL', '1', 'GOVERNER GEAR ST FT (BLACK)', 'گورنر گراری بلیک  FT ST', NULL, '0', 0, '2026-10-14 08:25:02', '2026-10-14 08:25:02', NULL, '10001096', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(1097, 4, '10', '1', NULL, 13, 1, 1, 'profile_only', 'GOV G ST ZH', '1', 'GOVERNER GEAR ST ZH', 'گورنر گراری چائینہ  ZH ST', NULL, '0', 0, '2026-10-14 08:25:53', '2026-10-14 08:25:53', NULL, '10001097', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(1098, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GG DT', '1', 'GOVERNER GOLI DT', 'گورنر گولی DT', NULL, '0', 0, '2026-10-14 08:28:12', '2026-10-14 08:28:12', NULL, '10001098', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(1099, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GG KM138 NTR', '1', 'GOVERNER GUTKA KM138 NTR', 'گورنر گٹکا  NTR KM138', NULL, '0', 0, '2026-10-14 08:31:16', '2026-10-14 08:31:16', NULL, '10001099', NULL, '0', NULL, 'KM138', '8409-9999', 'Standard', '0', '0', '0', 1),
(1100, 4, '10', '1', NULL, 1, 1, 1, 'profile_only', 'GG 18LD NTR', '1', 'GOVERNER GUTKA LD NTR', 'گورنر گٹکا  NTR LD', NULL, '0', 0, '2026-10-14 08:37:09', '2026-10-14 08:37:09', NULL, '10001100', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(1101, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GGT LD', '1', 'GOVERNER GUTKA TIKKI LD', 'گورنر گٹکا  ٹکی LD', NULL, '0', 0, '2026-10-14 08:41:25', '2026-10-14 08:41:25', NULL, '10001101', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(1102, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GOV K LD', '1', 'GOVERNER KILLI LD', 'گورنرکلی  LD', NULL, '0', 0, '2026-10-14 08:45:46', '2026-10-14 08:45:46', NULL, '10001102', NULL, '0', NULL, 'LD', '8409-9999', 'Standard', '0', '0', '0', 1),
(1103, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GOV K ST', '1', 'GOVERNER KILLI ST', 'گورنر کلی  ST', NULL, '0', 0, '2026-10-14 08:46:35', '2026-10-14 08:46:35', NULL, '10001103', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(1104, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GOV L ST', '1', 'GOVERNER LOCK ST', 'گورنر لاک  ST', NULL, '0', 0, '2026-10-14 08:49:54', '2026-10-14 08:49:54', NULL, '10001104', NULL, '0', NULL, 'ST', '8409-9999', 'Standard', '0', '0', '0', 1),
(1105, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GP 10HP', '1', 'GOVERNER PIN 10HP CHINA', 'گورنر پن چائینہ 10HP', NULL, '0', 0, '2026-10-14 08:51:55', '2026-10-14 08:51:55', NULL, '10001105', NULL, '0', NULL, '10HP', '8409-9999', 'Standard', '0', '0', '0', 1),
(1106, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GP 16DT', '1', 'GOVERNER PIN 16DT CHINA', 'گورنر پن چائینہ 16DT', NULL, '0', 0, '2026-10-14 08:53:05', '2026-10-14 08:53:05', NULL, '10001106', NULL, '0', NULL, '16DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(1107, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H STUD 16HP', '1', 'HEAD STUD 16HP', 'ہیڈ سٹڈ 16HP', NULL, '0', 0, '2026-10-14 08:54:50', '2026-10-14 08:54:50', NULL, '10001107', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1108, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FP DT', '1', 'FIBER PLATE DT', 'فائبر پلیٹ  DT', NULL, '0', 0, '2026-10-14 08:58:01', '2026-10-14 08:58:01', NULL, '10001107', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(1109, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GOV CH DT L', '1', 'GOVERNER CHATRI DT (LOHA)', 'گورنر چھتری لوہا  DT', NULL, '0', 0, '2026-10-14 09:03:11', '2026-10-14 09:03:11', NULL, '10001109', NULL, '0', NULL, 'DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(1110, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GG K4100', '1', 'GOVERNER GUTKA K4100', 'گورنر گٹکا  K4100', NULL, '0', 0, '2026-10-14 09:05:57', '2026-10-14 09:05:57', NULL, '10001110', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(1111, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GG KM186', '1', 'GOVERNER GUTKA KM186', 'گورنر گٹکا  KM186', NULL, '0', 0, '2026-10-14 09:07:00', '2026-10-14 09:07:00', NULL, '10001111', NULL, '0', NULL, 'KM186', '8409-9999', 'Standard', '0', '0', '0', 1),
(1112, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'GP 20DT', '1', 'GOVERNER PIN 20DT', 'گورنر پن چائینہ 20DT', NULL, '0', 0, '2026-10-14 09:08:51', '2026-10-14 09:08:51', NULL, '10001112', NULL, '0', NULL, '20DT', '8409-9999', 'Standard', '0', '0', '0', 1),
(1113, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'CYL LR4105 KH', '1', 'CYLINDER LINER LR4105 KHAKI', 'سیلو خاکی پیکنگ  LR4105', NULL, '0', 0, '2026-10-14 09:14:21', '2026-10-14 09:14:21', NULL, '10001113', NULL, '0', NULL, 'LR4105', '8409-9999', 'Standard', '0', '0', '0', 1),
(1114, 4, '10', '1', NULL, 21, 1, 1, 'profile_only', 'FWC K4100', '1', 'FREE WHEEL CARA K4100', 'فری ویل کڑہ  k4100', NULL, '0', 0, '2026-10-14 09:18:02', '2026-10-14 09:18:02', NULL, '10001114', NULL, '0', NULL, 'K4100', '8409-9999', 'Standard', '0', '0', '0', 1),
(1115, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H STUD 18HP', '1', 'HEAD STUD 18HP', 'ہیڈ سٹڈ 18HP', NULL, '0', 0, '2026-10-15 05:37:20', '2026-10-15 05:37:20', NULL, '10001115', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1116, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H STUD 6HP', '1', 'HEAD STUD 6HP', 'ہیڈ سٹڈ 6HP', NULL, '0', 0, '2026-10-15 05:38:13', '2026-10-15 05:38:13', NULL, '10001116', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1117, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H STUD KM138', '1', 'HEAD STUD KM138', 'ہیڈ سٹڈ KM138', NULL, '0', 0, '2026-10-15 05:39:19', '2026-10-15 05:39:19', NULL, '10001117', NULL, '0', NULL, 'KM138', '8541-4300', 'Standard', '0', '0', '0', 1),
(1118, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H STUD KM186', '1', 'HEAD STUD KM186', 'ہیڈ سٹڈ KM186', NULL, '0', 0, '2026-10-15 05:40:37', '2026-10-15 05:40:37', NULL, '10001118', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1119, 4, '9', '1', '2', 21, 1, 1, 'profile_only', 'H TIKI 10HP', '1', 'HEAD TIKI 10HP', 'ہیڈ ٹکی 10HP', NULL, '0', 0, '2026-10-15 05:47:23', '2026-10-15 05:47:23', NULL, '10001119', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1120, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H TIKI 12DT', '1', 'HEAD TIKI 12DT', 'ہیڈ ٹکی 12DT', NULL, '0', 0, '2026-10-15 05:48:35', '2026-10-15 05:48:35', NULL, '10001120', NULL, '0', NULL, '12DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1121, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H TIKI 12HP', '1', 'HEAD TIKI 12HP', 'ہیڈ ٹکی 12HP', NULL, '0', 0, '2026-10-15 05:52:21', '2026-10-15 05:52:21', NULL, '10001121', NULL, '0', NULL, '12HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1122, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H TIKI 16HP', '1', 'HEAD TIKI 16HP', 'ہیڈ ٹکی 16HP', NULL, '0', 0, '2026-10-15 05:54:00', '2026-10-15 05:54:00', NULL, '10001122', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1123, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H TIKI 6HP', '1', 'HEAD TIKI 6HP', 'ہیڈ ٹکی 6HP', NULL, '0', 0, '2026-10-15 05:54:54', '2026-10-15 05:54:54', NULL, '10001123', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1124, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H TIKI K4100', '1', 'HEAD TIKI K4100', 'ہیڈ ٹکی K4100', NULL, '0', 0, '2026-10-15 05:55:41', '2026-10-15 05:55:41', NULL, '10001124', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(1125, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'H TIKI SET 6HP', '1', 'HEAD TIKI SET 6HP', 'ہیڈ ٹکی سیٹ 6HP', NULL, '0', 0, '2026-10-15 05:56:39', '2026-10-15 05:56:39', NULL, '10001125', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1126, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HT R175', '1', 'HEAD TOOTI R175', 'ہیڈ ٹوٹی R175', NULL, '0', 0, '2026-10-15 05:58:39', '2026-10-15 05:58:39', NULL, '10001126', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1127, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HV KM148 CKD', '1', 'HEAD VALVE KM148 CKD', 'ہیڈ وال CKD KM148', NULL, '0', 0, '2026-10-15 05:59:52', '2026-10-15 05:59:52', NULL, '10001127', NULL, '0', NULL, 'KM148', '8541-4300', 'Standard', '0', '0', '0', 1),
(1128, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HV KM186 CKD', '1', 'HEAD VALVE KM186 CKD', 'ہیڈ وال CKD KM186', NULL, '0', 0, '2026-10-15 06:00:53', '2026-10-15 06:00:53', NULL, '10001128', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1129, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'HG SD1125', '1', 'HANDLE GEAR SD1125', 'ہینڈل گراری SD1125', NULL, '0', 0, '2026-10-15 06:03:02', '2026-10-15 06:03:02', NULL, '10001129', NULL, '0', NULL, 'SD1125', '8541-4300', 'Standard', '0', '0', '0', 1),
(1130, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'CP LD L', '1', 'CHAMBER PIPE LD LOCAL', 'چیمبر پائپ LD لوکل', NULL, '0', 0, '2026-10-15 06:04:19', '2026-10-15 06:04:19', NULL, '10001130', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1131, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'R C ST L', '1', 'RACE CHALLA ST LOCAL', 'ریس چھلا ST لوکل', NULL, '0', 0, '2026-10-15 06:06:51', '2026-10-15 06:06:51', NULL, '10001131', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1132, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'AMS 16HP O/S', '1', 'AUTO MIZER STUD 16HP OVER SIZE', 'آٹو مائزر سٹڈ O/S 16HP', NULL, '0', 0, '2026-10-15 06:09:13', '2026-10-15 06:09:13', NULL, '10001132', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1133, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'GST 6HP L', '1', 'GHORI STUD 6HP LOCAL', 'گھوڑی سٹڈ 6HP لوکل', NULL, '0', 0, '2026-10-15 06:12:08', '2026-10-15 06:12:08', NULL, '10001133', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1134, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'H PIN ST L', '1', 'HANDLE PIN ST LOCAL', 'ہینڈل پن لوکل ST', NULL, '0', 0, '2026-10-15 06:24:18', '2026-10-15 06:24:18', NULL, '10001134', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1135, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'SCB 16HP L', '1', 'SIDE COVER BOLT 16HP LOCAL', 'سائیڈ کور بولٹ 16HP لوکل', NULL, '0', 0, '2026-10-15 06:25:59', '2026-10-15 06:25:59', NULL, '10001135', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1136, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'SCB 18HP L', '1', 'SIDE COVER BOLT 18HP LOCAL', 'سائیڈ کور بولٹ 18HP لوکل', NULL, '0', 0, '2026-10-15 06:27:21', '2026-10-15 06:27:21', NULL, '10001136', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1137, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'SCB LD L', '1', 'SIDE COVER BOLT LD LOCAL', 'سائیڈ کور بولٹ LD لوکل', NULL, '0', 0, '2026-10-15 06:28:27', '2026-10-15 06:28:27', NULL, '10001137', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1138, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'TK ST L', '1', 'TANKI KUNDA ST LOCAL', 'ٹینکی کنڈا ST لوکل', NULL, '0', 0, '2026-10-15 06:29:26', '2026-10-15 06:29:26', NULL, '10001138', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1139, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'TC 6HP L S', '1', 'TAPPET COVER 6HP LOCAL SILVER', 'ٹیپٹ کور 6HP لوکل سلور', NULL, '0', 0, '2026-10-15 06:31:11', '2026-10-15 06:31:11', NULL, '10001139', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1);
INSERT INTO `products` (`id`, `branch_id`, `creater_id`, `category_id`, `sub_category_id`, `brand_id`, `is_part`, `is_assembled`, `completion_status`, `item_code`, `unit_id`, `item_name`, `item_name_urdu`, `color`, `price`, `alert_quantity`, `created_at`, `updated_at`, `deleted_at`, `barcode_path`, `initial_stock`, `wholesale_price`, `image`, `model`, `hs_code`, `pack_type`, `pack_qty`, `piece_per_pack`, `loose_piece`, `type_id`) VALUES
(1140, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JAIN KET K4105', '1', 'JAIN KET K4105', 'جین کٹ K4105', NULL, '0', 0, '2026-10-15 06:38:29', '2026-10-15 06:38:29', NULL, '10001140', NULL, '0', NULL, 'K4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1141, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 10HP', '1', 'JAIN KIT 10HP', 'جین کٹ 10HP', NULL, '0', 0, '2026-10-15 06:47:34', '2026-10-15 06:47:34', NULL, '10001141', NULL, '0', NULL, '10HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1142, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 16DT', '1', 'JAIN KIT 16DT', 'جین کٹ 16DT', NULL, '0', 0, '2026-10-15 06:51:21', '2026-10-15 06:51:21', NULL, '10001142', NULL, '0', NULL, '16DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1143, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'JK 16DT NTR', '1', 'JAIN KIT 16DT NTR', 'جین کٹ NTR 16DT', NULL, '0', 0, '2026-10-15 06:52:33', '2026-10-15 06:52:33', NULL, '10001143', NULL, '0', NULL, '16DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1144, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'JK 16DT NTR', '1', 'JAIN KIT 16DT NTR', 'جین کٹ NTR 16DT', NULL, '0', 0, '2026-10-15 06:52:35', '2026-10-15 06:52:35', NULL, '10001143', NULL, '0', NULL, '16DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1145, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'JK 16HP NTR C', '1', 'JAIN KIT 16HP NTR COMPLETE', 'جین کٹ NTR 16HP مکمل', NULL, '0', 0, '2026-10-15 06:53:49', '2026-10-15 06:53:49', NULL, '10001145', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1146, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 20DF CKD', '1', 'JAIN KIT 20DF CKD', 'جین کٹ CKD 20DF', NULL, '0', 0, '2026-10-15 06:55:04', '2026-10-15 06:55:04', NULL, '10001146', NULL, '0', NULL, '20DF', '8541-4300', 'Standard', '0', '0', '0', 1),
(1147, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'JK 20HP NTR', '1', 'JAIN KIT 20HP NTR', 'جین کٹ NTR 20HP', NULL, '0', 0, '2026-10-15 06:56:23', '2026-10-15 06:56:23', NULL, '10001147', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1148, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'JK 20HP NTR C', '1', 'JAIN KIT 20HP NTR COMPLETE', 'جین کٹ NTR 20HP مکمل', NULL, '0', 0, '2026-10-15 06:57:46', '2026-10-15 06:57:46', NULL, '10001148', NULL, '0', NULL, '20HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1149, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'JK 20LD NTR', '1', 'JAIN KIT 20LD NTR', 'جین کٹ NTR 20LD', NULL, '0', 0, '2026-10-15 06:58:56', '2026-10-15 06:58:56', NULL, '10001149', NULL, '0', NULL, '20LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1150, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 2105', '1', 'JAIN KIT 2105', 'جین کٹ 2105', NULL, '0', 0, '2026-10-15 07:00:01', '2026-10-15 07:00:01', NULL, '10001150', NULL, '0', NULL, '2105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1151, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 2110', '1', 'JAIN KIT 2110', 'جین کٹ 2110', NULL, '0', 0, '2026-10-15 07:00:55', '2026-10-15 07:00:55', NULL, '10001151', NULL, '0', NULL, '2110', '8541-4300', 'Standard', '0', '0', '0', 1),
(1152, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 25HP', '1', 'JAIN KIT 25HP', 'جین کٹ 25HP', NULL, '0', 0, '2026-10-15 07:01:42', '2026-10-15 07:01:42', NULL, '10001152', NULL, '0', NULL, '25HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1153, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'JK 25HP NTR C', '1', 'JAIN KIT 25HP NTR COMPLETE', 'جین کٹ NTR 25HP مکمل', NULL, '0', 0, '2026-10-15 07:02:39', '2026-10-15 07:02:39', NULL, '10001153', NULL, '0', NULL, '25HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1154, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 295 23 H', '1', 'JAIN KIT 295 23 HOLES', 'جین کٹ 295 23 سوراخ', NULL, '0', 0, '2026-10-15 07:04:27', '2026-10-15 07:04:27', NULL, '10001154', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(1155, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 295 24 H', '1', 'JAIN KIT 295 24 HOLES', 'جین کٹ 295 24 سوراخ', NULL, '0', 0, '2026-10-15 07:06:24', '2026-10-15 07:06:24', NULL, '10001155', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(1156, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 295 24 H', '1', 'JAIN KIT 295 24 HOLES', 'جین کٹ 295 24 سوراخ', NULL, '0', 0, '2026-10-15 07:06:25', '2026-10-15 07:06:25', NULL, '10001155', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(1157, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 295 24 H', '1', 'JAIN KIT 295 24 HOLES', 'جین کٹ 295 24 سوراخ', NULL, '0', 0, '2026-10-15 07:06:25', '2026-10-15 07:06:25', NULL, '10001155', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(1158, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 495A', '1', 'JAIN KIT 495A', 'جین کٹ 495A', NULL, '0', 0, '2026-10-15 07:08:18', '2026-10-15 07:08:18', NULL, '10001158', NULL, '0', NULL, '495A', '8541-4300', 'Standard', '0', '0', '0', 1),
(1159, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 6HP', '1', 'JAIN KIT 6HP', 'جین کٹ R175', NULL, '0', 0, '2026-10-15 07:09:07', '2026-10-15 07:09:07', NULL, '10001159', NULL, '0', NULL, 'R175', '8541-4300', 'Standard', '0', '0', '0', 1),
(1160, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK 8HP', '1', 'JAIN KIT 8HP', 'جین کٹ R180', NULL, '0', 0, '2026-10-15 07:15:11', '2026-10-15 07:15:11', NULL, '10001160', NULL, '0', NULL, 'R180', '8541-4300', 'Standard', '0', '0', '0', 1),
(1161, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK K4100', '1', 'JAIN KIT K4100', 'جین کٹ K4100', NULL, '0', 0, '2026-10-15 07:16:14', '2026-10-15 07:16:14', NULL, '10001161', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(1162, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK KM138', '1', 'JAIN KIT KM138', 'جین کٹ KM138', NULL, '0', 0, '2026-10-15 07:17:44', '2026-10-15 07:17:44', NULL, '10001162', NULL, '0', NULL, 'KM138', '8541-4300', 'Standard', '0', '0', '0', 1),
(1163, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK KM148', '1', 'JAIN KIT KM148', 'جین کٹ KM148', NULL, '0', 0, '2026-10-15 07:18:38', '2026-10-15 07:18:38', NULL, '10001163', NULL, '0', NULL, 'KM148', '8541-4300', 'Standard', '0', '0', '0', 1),
(1164, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK KM186', '1', 'JAIN KIT KM186', 'جین کٹ KM186', NULL, '0', 0, '2026-10-15 07:20:05', '2026-10-15 07:20:05', NULL, '10001164', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1165, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'JK KM186 NTR', '1', 'JAIN KIT KM186 NTR', 'جین کٹ NTR KM186', NULL, '0', 0, '2026-10-15 07:21:12', '2026-10-15 07:21:12', NULL, '10001165', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1166, 4, '9', '1', '3', 1, 1, 1, 'profile_only', 'JK LD NTR', '1', 'JAIN KIT LD NTR', 'جین کٹ NTR LD', NULL, '0', 0, '2026-10-15 07:32:30', '2026-10-15 07:32:30', NULL, '10001166', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1167, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK LR4105', '1', 'JAIN KIT LR4105', 'جین کٹ LR4105', NULL, '0', 0, '2026-10-15 07:33:29', '2026-10-15 07:33:29', NULL, '10001167', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1168, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK LR6105', '1', 'JAIN KIT LR6105', 'جین کٹ LR6105', NULL, '0', 0, '2026-10-15 07:47:27', '2026-10-15 07:47:27', NULL, '10001168', NULL, '0', NULL, 'LR6105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1169, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'JK ST NTR', '1', 'JAIN KIT ST NTR', 'جین کٹ NTR  ST', NULL, '0', 0, '2026-10-15 07:48:32', '2026-10-15 07:48:32', NULL, '10001169', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1170, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK ST S', '1', 'JAIN KIT ST SIMPLE', 'جین کٹ ST', NULL, '0', 0, '2026-10-15 07:49:28', '2026-10-15 07:49:28', NULL, '10001170', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1171, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'JK YD4102', '1', 'JAIN KIT YD4102', 'جین کٹ YD4102', NULL, '0', 0, '2026-10-15 07:50:36', '2026-10-15 07:50:36', NULL, '10001171', NULL, '0', NULL, '4102', '8541-4300', 'Standard', '0', '0', '0', 1),
(1172, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'AC 6HP L S', '1', 'AIR CLEANER 6HP LOCAL SPEACIAL', 'ائر کلینر LOCAL 6HP', NULL, '0', 0, '2026-10-15 08:32:17', '2026-10-15 08:32:17', NULL, '10001172', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1173, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'S ST L R NO 1', '1', 'SILENCER ST LOCAL RED WAZNI', 'سلنسر لوکل وزنی ST لال', NULL, '0', 0, '2026-10-15 08:34:28', '2026-10-15 08:34:28', NULL, '10001173', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1174, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'KT BIG C', '1', 'KUNDA TEE 16HP BIG CHINA', 'کنڈا ٹی 16HP بری چائنہ', NULL, '0', 0, '2026-10-15 08:36:03', '2026-10-15 08:36:03', NULL, '10001174', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1175, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'KT LD', '1', 'KUNDA TEE LD', 'کنڈا ٹی LD', NULL, '0', 0, '2026-10-15 08:37:13', '2026-10-15 08:37:13', NULL, '10001175', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1176, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'KT S C', '1', 'KUNDA TEE SMALL CHINA', 'کنڈا ٹی چھوٹی چائنہ', NULL, '0', 0, '2026-10-15 08:38:42', '2026-10-15 08:38:42', NULL, '10001176', NULL, '0', NULL, 'TEE', '8541-4300', 'Standard', '0', '0', '0', 1),
(1177, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'L DT', '1', 'LATO DT', 'لاٹو DT', NULL, '0', 0, '2026-10-15 08:39:33', '2026-10-15 08:39:33', NULL, '10001177', NULL, '0', NULL, 'DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1178, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'L ST', '1', 'LATO ST', 'لاٹو ST', NULL, '0', 0, '2026-10-15 08:40:24', '2026-10-15 08:40:24', NULL, '10001178', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1179, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'LP LR4105', '1', 'LIFTY PUMP LR4105', 'لفٹی پمپ LR4105', NULL, '0', 0, '2026-10-15 08:43:57', '2026-10-15 08:43:57', NULL, '10001179', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1180, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'LP YTR4100', '1', 'LIFTY PUMP YTR4100', 'لفٹی پمپ YTR4100', NULL, '0', 0, '2026-10-15 08:44:56', '2026-10-15 08:44:56', NULL, '10001180', NULL, '0', NULL, 'YTR4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(1181, 4, '9', '1', NULL, 2, 1, 1, 'profile_only', 'LK KM148 NTR D', '1', 'LINER KIT KM148 NTR DIAMOND', 'لائنر کٹ NTR D KM148', NULL, '0', 0, '2026-10-16 06:22:38', '2026-10-16 06:22:38', NULL, '10001181', NULL, '0', NULL, 'KM148', '8541-4300', 'Standard', '0', '0', '0', 1),
(1182, 4, '9', '1', NULL, 19, 1, 1, 'profile_only', 'LK KM148 S', '1', 'LINER KIT KM148 SUN BRAND', 'لائنر کٹ KM148 سورج', NULL, '0', 0, '2026-10-16 06:23:46', '2026-10-16 06:23:46', NULL, '10001182', NULL, '0', NULL, 'KM148', '8541-4300', 'Standard', '0', '0', '0', 1),
(1183, 4, '9', '1', NULL, 19, 1, 1, 'profile_only', 'LK KM160 S', '1', 'LINER KIT KM160 SUN BRAND', 'لائنر کٹ KM160 سورج', NULL, '0', 0, '2026-10-16 06:25:37', '2026-10-16 06:25:37', NULL, '10001183', NULL, '0', NULL, 'KM160', '8541-4300', 'Standard', '0', '0', '0', 1),
(1184, 4, '9', '1', NULL, 19, 1, 1, 'profile_only', 'LK KM173 S', '1', 'LINER KIT KM173 SUN BRAND', 'لائنر کٹ KM173 سورج', NULL, '0', 0, '2026-10-16 06:27:27', '2026-10-16 06:27:27', NULL, '10001184', NULL, '0', NULL, 'KM173', '8541-4300', 'Standard', '0', '0', '0', 1),
(1185, 4, '9', '1', NULL, 19, 1, 1, 'profile_only', 'LK KM186 S', '1', 'LINER KIT KM186 SUN BRAND', 'لائنر کٹ KM186 سورج', NULL, '0', 0, '2026-10-16 06:29:29', '2026-10-16 06:29:29', NULL, '10001185', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1186, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'LK YD4102', '1', 'LINER KIT YD4102', 'لائنر کٹ YD4102', NULL, '0', 0, '2026-10-16 06:30:27', '2026-10-16 06:30:27', NULL, '10001186', NULL, '0', NULL, 'YD4102', '8541-4300', 'Standard', '0', '0', '0', 1),
(1187, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'LK YD4105', '1', 'LINER KIT YD4105', 'لائنر کٹ YD4105', NULL, '0', 0, '2026-10-16 06:31:26', '2026-10-16 06:31:26', NULL, '10001187', NULL, '0', NULL, 'YD4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1188, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'LK YD490', '1', 'LINER KIT YD490', 'لائنر کٹ YD490', NULL, '0', 0, '2026-10-16 06:32:24', '2026-10-16 06:32:24', NULL, '10001188', NULL, '0', NULL, 'YD490', '8541-4300', 'Standard', '0', '0', '0', 1),
(1189, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'LK YD495', '1', 'LINER KIT YD495', 'لائنر کٹ YD495', NULL, '0', 0, '2026-10-16 06:33:18', '2026-10-16 06:33:18', NULL, '10001189', NULL, '0', NULL, 'YD495', '8541-4300', 'Standard', '0', '0', '0', 1),
(1190, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'LK YD495 R', '1', 'LINER KIT YD495 ROUND', 'لائنر کٹ ROUND YD495', NULL, '0', 0, '2026-10-16 06:34:26', '2026-10-16 06:34:26', NULL, '10001190', NULL, '0', NULL, 'YD495', '8541-4300', 'Standard', '0', '0', '0', 1),
(1191, 4, '9', '1', NULL, 17, 1, 1, 'profile_only', 'LK ZH1125 R', '1', 'LINER KIT ZH1125 R', 'لائنر کٹ RABBIT ZH1125', NULL, '0', 0, '2026-10-16 06:36:07', '2026-10-16 06:36:07', NULL, '10001191', NULL, '0', NULL, 'ZH1125', '8541-4300', 'Standard', '0', '0', '0', 1),
(1192, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'LK ZH4102', '1', 'LINER KIT ZH4102', 'لائنر کٹ ZH4102', NULL, '0', 0, '2026-10-16 06:37:07', '2026-10-16 06:37:07', NULL, '10001192', NULL, '0', NULL, 'ZH4102', '8541-4300', 'Standard', '0', '0', '0', 1),
(1193, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE K4100 000', '1', 'MAIN WHITE K4100 000', 'مین سفید    K4100    00', NULL, '0', 0, '2026-10-16 06:41:13', '2026-10-16 06:41:13', NULL, '10001193', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(1194, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE K4100 025', '1', 'MAIN  WHITE K4100 025', 'مین سفید    025   K4100', NULL, '0', 0, '2026-10-16 06:42:26', '2026-10-16 06:42:26', NULL, '10001194', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(1195, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE K4100 050', '1', 'MAIN WHITE K4100 050', 'مین سفید    050   K4100', NULL, '0', 0, '2026-10-16 06:43:15', '2026-10-16 06:43:15', NULL, '10001195', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(1196, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE K4100 075', '1', 'MAIN WHITE K4100 075', 'مین سفید   075   K4100', NULL, '0', 0, '2026-10-16 06:44:49', '2026-10-16 06:44:49', NULL, '10001196', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(1197, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE K4100 100', '1', 'MAIN WHITE K4100 100', 'مین سفید   100    K4100', NULL, '0', 0, '2026-10-16 06:46:17', '2026-10-16 06:46:17', NULL, '10001197', NULL, '0', NULL, 'K4100', '8541-4300', 'Standard', '0', '0', '0', 1),
(1198, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE LR4105 050', '1', 'MAIN WHITE LR4105 050', 'مین سفید    050  LR4105', NULL, '0', 0, '2026-10-16 06:47:41', '2026-10-16 06:47:41', NULL, '10001198', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1199, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 050', '1', 'MAIN WHITE 050', 'مین سفید 050', NULL, '0', 0, '2026-10-16 06:49:47', '2026-10-16 06:49:47', NULL, '10001199', NULL, '0', NULL, '050', '8541-4300', 'Standard', '0', '0', '0', 1),
(1200, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 125', '1', 'MAIN WHITE 125', 'مین سفید 125', NULL, '0', 0, '2026-10-16 06:50:32', '2026-10-16 06:50:32', NULL, '10001200', NULL, '0', NULL, '125', '8541-4300', 'Standard', '0', '0', '0', 1),
(1201, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 150', '1', 'MIAN WHITE 150', 'مین سفید 150', NULL, '0', 0, '2026-10-16 06:51:31', '2026-10-16 06:51:31', NULL, '10001201', NULL, '0', NULL, '150', '8541-4300', 'Standard', '0', '0', '0', 1),
(1202, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 175', '1', 'MAIN WHITE 175', 'مین سفید  175', NULL, '0', 0, '2026-10-16 06:52:48', '2026-10-16 06:52:48', NULL, '10001202', NULL, '0', NULL, '175', '8541-4300', 'Standard', '0', '0', '0', 1),
(1203, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 2105 000', '1', 'MAIN WHITE 2105 000', 'مین سفید   2105 000', NULL, '0', 0, '2026-10-16 07:05:19', '2026-10-16 07:05:19', NULL, '10001203', NULL, '0', NULL, '2105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1204, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 2105 025', '1', 'MAIN WHITE 2105 025', 'مین سفید 2105 025', NULL, '0', 0, '2026-10-16 07:08:29', '2026-10-16 07:08:29', NULL, '10001204', NULL, '0', NULL, '2105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1205, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 2105 050', '1', 'MAIN WHITE 2105 050', 'مین سفید 2105 050', NULL, '0', 0, '2026-10-17 04:47:28', '2026-10-17 04:47:28', NULL, '10001205', NULL, '0', NULL, '2105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1206, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 250', '1', 'MIAN WHITE 250', 'مین سفید 250', NULL, '0', 0, '2026-10-17 05:42:25', '2026-10-17 05:42:25', NULL, '10001206', NULL, '0', NULL, '250', '8541-4300', 'Standard', '0', '0', '0', 1),
(1207, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 275', '1', 'MAIN WHITE 275', 'مین سفید 275', NULL, '0', 0, '2026-10-17 05:43:12', '2026-10-17 05:43:12', NULL, '10001207', NULL, '0', NULL, '275', '8541-4300', 'Standard', '0', '0', '0', 1),
(1208, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 295 000', '1', 'MAIN WHITE 295 000', 'مین سفید 295 000', NULL, '0', 0, '2026-10-17 05:50:13', '2026-10-17 05:50:13', NULL, '10001208', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(1209, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 295 050', '1', 'MAIN WHITE 295 050', 'مین سفید 295 050', NULL, '0', 0, '2026-10-17 05:51:49', '2026-10-17 05:51:49', NULL, '10001209', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(1210, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 295 075', '1', 'MAIN WHITE 295 075', 'مین سفید 295 075', NULL, '0', 0, '2026-10-17 05:52:44', '2026-10-17 05:52:44', NULL, '10001210', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(1211, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 295 100', '1', 'MAIN WHITE 295 100', 'مین سفید 295 100', NULL, '0', 0, '2026-10-17 05:54:02', '2026-10-17 05:54:02', NULL, '10001211', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(1212, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 300', '1', 'MAIN WHITE 300', 'مین سفید 300', NULL, '0', 0, '2026-10-17 05:54:41', '2026-10-17 05:54:41', NULL, '10001212', NULL, '0', NULL, '300', '8541-4300', 'Standard', '0', '0', '0', 1),
(1213, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 350', '1', 'MAIN WHITE 350', 'مین سفید 350', NULL, '0', 0, '2026-10-17 05:55:27', '2026-10-17 05:55:27', NULL, '10001213', NULL, '0', NULL, '350', '8541-4300', 'Standard', '0', '0', '0', 1),
(1214, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 6HP 000', '1', 'M WHITE 6HP 000', 'مین سفید 00 6HP', NULL, '0', 0, '2026-10-17 05:56:27', '2026-10-17 05:56:27', NULL, '10001214', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1215, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'MP 16DT', '1', 'MAIN PLATE 16DT', 'مین ہلیٹ 16DT', NULL, '0', 0, '2026-10-17 06:08:18', '2026-10-17 06:08:18', NULL, '10001215', NULL, '0', NULL, '16DT', '8541-4300', 'Standard', '0', '0', '0', 1),
(1216, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'MP 6HP', '1', 'MAIN PLATE 6HP', 'مین پلیٹ 6HP', NULL, '0', 0, '2026-10-17 06:10:34', '2026-10-17 06:10:34', NULL, '10001216', NULL, '0', NULL, '6HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1217, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'MP KM160', '1', 'MAIN PLATE KM160', 'مین پلیٹ KM160', NULL, '0', 0, '2026-10-17 06:11:18', '2026-10-17 06:11:18', NULL, '10001217', NULL, '0', NULL, 'KM160', '8541-4300', 'Standard', '0', '0', '0', 1),
(1218, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'MP KM186', '1', 'MAIN PLATE KM186', 'مین پلیٹ KM186', NULL, '0', 0, '2026-10-17 06:11:58', '2026-10-17 06:11:58', NULL, '10001218', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1219, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'MP LD 6314', '1', 'MAIN PLATE LD 6314', 'مین پلیٹ  LD 6314', NULL, '0', 0, '2026-10-17 06:14:22', '2026-10-17 06:14:22', NULL, '10001219', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1220, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'MP LD 6315', '1', 'MAIN PLATE LD 6315', 'مین پلیٹ LD 6315', NULL, '0', 0, '2026-10-17 06:15:18', '2026-10-17 06:15:18', NULL, '10001220', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1221, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'MP ST', '1', 'MAIN PLATE ST', 'مین پلیٹ ST', NULL, '0', 0, '2026-10-17 06:16:23', '2026-10-17 06:16:23', NULL, '10001221', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1222, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'MP ST 6315', '1', 'MAIN PLATE ST 6315', 'مین پلیٹ ST 6315', NULL, '0', 0, '2026-10-17 06:17:16', '2026-10-17 06:17:16', NULL, '10001222', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1223, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 000', '1', 'MAIN WHITE 000', 'مین سفید 000', NULL, '0', 0, '2026-10-17 06:28:23', '2026-10-17 06:28:23', NULL, '10001223', NULL, '0', NULL, '000', '8541-4300', 'Standard', '0', '0', '0', 1),
(1224, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 025', '1', 'MAIN WHITE 025', 'مین سفید 025', NULL, '0', 0, '2026-10-17 06:29:32', '2026-10-17 06:29:32', NULL, '10001224', NULL, '0', NULL, '025', '8541-4300', 'Standard', '0', '0', '0', 1),
(1225, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 075', '1', 'MAIN WHITE 075', 'مین سفید 075', NULL, '0', 0, '2026-10-17 06:30:13', '2026-10-17 06:30:13', NULL, '10001225', NULL, '0', NULL, '075', '8541-4300', 'Standard', '0', '0', '0', 1),
(1226, 4, '9', '1', NULL, 17, 1, 1, 'profile_only', 'M WHITE 075 R', '1', 'MAIN WHITE 075 RABBIT', 'مین سفید 075 RABBIT', NULL, '0', 0, '2026-10-17 06:35:48', '2026-10-17 06:35:48', NULL, '10001226', NULL, '0', NULL, '075', '8541-4300', 'Standard', '0', '0', '0', 1),
(1227, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 100', '1', 'MAIN WHITE 100', 'مین سفید 100', NULL, '0', 0, '2026-10-17 06:36:38', '2026-10-17 06:36:38', NULL, '10001227', NULL, '0', NULL, '100', '8541-4300', 'Standard', '0', '0', '0', 1),
(1228, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 200', '1', 'MAIN WHITE 200', 'مین سفید 200', NULL, '0', 0, '2026-10-17 06:37:16', '2026-10-17 06:37:16', NULL, '10001228', NULL, '0', NULL, '200', '8541-4300', 'Standard', '0', '0', '0', 1),
(1229, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 225', '1', 'MAIN WHITE 225', 'مین سفید 225', NULL, '0', 0, '2026-10-17 06:38:06', '2026-10-17 06:38:06', NULL, '10001229', NULL, '0', NULL, '225', '8541-4300', 'Standard', '0', '0', '0', 1),
(1230, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 295 025', '1', 'MAIN WHITE 295 025', 'مین سفید 295 025', NULL, '0', 0, '2026-10-17 06:39:13', '2026-10-17 06:39:13', NULL, '10001230', NULL, '0', NULL, '025', '8541-4300', 'Standard', '0', '0', '0', 1),
(1231, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE 325', '1', 'MAIN WHITE 325', 'مین سفید 325', NULL, '0', 0, '2026-10-17 06:42:52', '2026-10-17 06:42:52', NULL, '10001231', NULL, '0', NULL, '325', '8541-4300', 'Standard', '0', '0', '0', 1),
(1232, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE LR4105 000', '1', 'MAIN WHITE LR4105 000', 'مین سفید LR4105 000', NULL, '0', 0, '2026-10-17 06:44:54', '2026-10-17 06:44:54', NULL, '10001232', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1233, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE LR4105 025', '1', 'MAIN WHITE LR4105 025', 'مین سفید LR4105 025', NULL, '0', 0, '2026-10-17 06:47:42', '2026-10-17 06:47:42', NULL, '10001233', NULL, '0', NULL, 'LR4105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1234, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE LR6105 000', '1', 'MAIN WHITE LR6105 000', 'مین سفید LR6105 000', NULL, '0', 0, '2026-10-17 07:02:11', '2026-10-17 07:02:11', NULL, '10001234', NULL, '0', NULL, 'LR6105', '8541-4300', 'Standard', '0', '0', '0', 1),
(1235, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'M WHITE YD4102', '1', 'MAIN WHITE YD4102', 'مین سفید YD4102', NULL, '0', 0, '2026-10-17 07:02:55', '2026-10-17 07:02:55', NULL, '10001235', NULL, '0', NULL, 'YD4102', '8541-4300', 'Standard', '0', '0', '0', 1),
(1236, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'BP LD L 6314', '1', 'BEARING PLATE LD LOCAL', 'بیرنگ پلیٹ لوکل LD 6314', NULL, '0', 0, '2026-10-17 07:14:37', '2026-10-17 07:14:37', NULL, '10001236', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1237, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'BP LD L 6315', '1', 'BEARING PLATE LD LOCAL 6315', 'بیرنگ پلیٹ لوکل LD 6315', NULL, '0', 0, '2026-10-17 07:16:28', '2026-10-17 07:16:28', NULL, '10001237', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1238, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'BP ST L 6314', '1', 'BEARING PLATE ST LOCAL 6314', 'بیرنگ پلیٹ لوکل ST 6314', NULL, '0', 0, '2026-10-17 07:17:31', '2026-10-17 07:17:31', NULL, '10001238', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1239, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'N 16HP IJ', '1', 'NOZZLE 16HP IJ', 'نوزل IJ 16HP', NULL, '0', 0, '2026-10-17 07:48:33', '2026-10-17 07:48:33', NULL, '10001239', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1240, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'N 16HP IJ F', '1', 'NOZZLE 16HP IJ F', 'نوزل F IJ 16HP', NULL, '0', 0, '2026-10-17 07:49:47', '2026-10-17 07:49:47', NULL, '10001240', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1241, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'N 16HP JD', '1', 'NOZZLE 16HP JD', 'نوزل JD 16HP', NULL, '0', 0, '2026-10-17 07:54:01', '2026-10-17 07:54:01', NULL, '10001241', NULL, '0', NULL, 'JD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1242, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'N 16HP JS', '1', 'NOZZLE 16HP JS', 'نوزل JS 16HP', NULL, '0', 0, '2026-10-17 07:55:29', '2026-10-17 07:55:29', NULL, '10001242', NULL, '0', NULL, 'JS', '8541-4300', 'Standard', '0', '0', '0', 1),
(1243, 4, '9', '1', NULL, 34, 1, 1, 'profile_only', 'N 16HP JSD', '1', 'NOZZLE 16HP JSD', 'نوزل JSD 16HP', NULL, '0', 0, '2026-10-17 07:56:33', '2026-10-17 07:56:33', NULL, '10001243', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1244, 4, '9', '1', NULL, 15, 1, 1, 'profile_only', 'N 16HP LFN', '1', 'NOZZLE 16HP LFN', 'نوزل LFN 16HP', NULL, '0', 0, '2026-10-17 07:57:55', '2026-10-17 07:57:55', NULL, '10001244', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1245, 4, '9', '1', NULL, 7, 1, 1, 'profile_only', 'N 16HP NPC', '1', 'NOZZLE 16HP NPC', 'نوزل NPC 16HP', NULL, '0', 0, '2026-10-17 07:58:52', '2026-10-17 07:58:52', NULL, '10001245', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1246, 4, '9', '1', NULL, 7, 1, 1, 'profile_only', 'N 16HP NPC F', '1', 'NOZZLE 16HP NPC F', 'نوزل NPC F 16HP', NULL, '0', 0, '2026-10-17 07:59:54', '2026-10-17 07:59:54', NULL, '10001246', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1247, 4, '9', '1', NULL, 2, 1, 1, 'profile_only', 'N 16HP NTR D', '1', 'NOZZLE 16HP NTR DIAMOND', 'نوزل NTR D 16HP', NULL, '0', 0, '2026-10-17 08:33:56', '2026-10-17 08:33:56', NULL, '10001247', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1248, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'N 16HP NTR G', '1', 'NOZZLE 16HP NTR 6MM', 'نوزل6MM NTR 16HP', NULL, '0', 0, '2026-10-17 08:35:34', '2026-10-17 08:35:34', NULL, '10001248', NULL, '0', NULL, '16P', '8541-4300', 'Standard', '0', '0', '0', 1),
(1249, 4, '9', '1', NULL, 6, 1, 1, 'profile_only', 'N 16HP TCL', '1', 'NOZZLE 16HP TCL', 'نوزل TCL 16HP', NULL, '0', 0, '2026-10-17 08:36:43', '2026-10-17 08:36:43', NULL, '10001249', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1250, 4, '9', '1', NULL, 8, 1, 1, 'profile_only', 'N 18HP DLP', '1', 'NOZZLE 18HP DELPHI', 'نوزل DELPHI 18HP', NULL, '0', 0, '2026-10-17 08:49:07', '2026-10-17 08:49:07', NULL, '10001250', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1251, 4, '9', '1', NULL, 4, 1, 1, 'profile_only', 'N 18HP HB', '1', 'NOZZLE 18HP HB', 'نوزل HB 18HP', NULL, '0', 0, '2026-10-17 08:51:13', '2026-10-17 08:51:13', NULL, '10001251', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1252, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'N 18HP IJ', '1', 'NOZZLE 18HP IJ', 'نوزل IJ 18HP', NULL, '0', 0, '2026-10-17 08:53:12', '2026-10-17 08:53:12', NULL, '10001252', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1253, 4, '9', '1', NULL, 15, 1, 1, 'profile_only', 'N 18HP LFN', '1', 'NOZZLE 18HP LFN', 'نوزل LFN 18HP', NULL, '0', 0, '2026-10-17 08:54:10', '2026-10-17 08:54:10', NULL, '10001253', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1254, 4, '9', '1', NULL, 7, 1, 1, 'profile_only', 'N 18HP NPC F', '1', 'NOZZLE 18HP NPC F', 'نوزل F NPC 18HP', NULL, '0', 0, '2026-10-17 08:55:54', '2026-10-17 08:55:54', NULL, '10001254', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1255, 4, '9', '1', NULL, 2, 1, 1, 'profile_only', 'N 18HP NTR D', '1', 'NOZZLE 18HP NTR DIAMOND', 'نوزل NTR D 18HP', NULL, '0', 0, '2026-10-17 08:58:09', '2026-10-17 08:58:09', NULL, '10001255', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1256, 4, '9', '1', NULL, 6, 1, 1, 'profile_only', 'N 18HP TCL', '1', 'NOZZLE 18HP TCL', 'نوزل TCL 18HP', NULL, '0', 0, '2026-10-17 09:02:26', '2026-10-17 09:02:26', NULL, '10001256', NULL, '0', NULL, '18HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1257, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'N 25HP IJ 1', '1', 'NOZZLE 25HP IJ 1', 'نوزل IJ 25HP', NULL, '0', 0, '2026-10-17 09:03:35', '2026-10-17 09:03:35', NULL, '10001257', NULL, '0', NULL, '25HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1258, 4, '9', '1', NULL, 15, 1, 1, 'profile_only', 'N 25HP LFN', '1', 'NOZZLE 25HP LFN', 'نوزل LFN 25HP', NULL, '0', 0, '2026-10-17 09:04:38', '2026-10-17 09:04:38', NULL, '10001258', NULL, '0', NULL, '25HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1259, 4, '9', '1', NULL, 7, 1, 1, 'profile_only', 'N 25HP NPC', '1', 'NOZZLE 25HP NPC', 'نوزل NPC 25HP', NULL, '0', 0, '2026-10-17 09:05:27', '2026-10-17 09:05:27', NULL, '10001259', NULL, '0', NULL, '25HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1260, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WBKJ ST LOCAL', '1', 'WATER BODY KUPA JAIN ST LOCAL', 'واٹر باڈی کپہ جین ST لوکل', NULL, '0', 0, '2026-10-19 08:11:38', '2026-10-19 08:11:38', NULL, '10001260', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1261, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WBFJ ST G L', '1', 'WATER BODY FLUNCH JAIN ST GOAL LOCAL', 'واٹر باڈی فلنچ جین گول ST لوکل', NULL, '0', 0, '2026-10-20 03:28:14', '2026-10-20 03:28:14', NULL, '10001261', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1262, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WP LD LOCAL', '1', 'WATER PLATE LD LOCAL DAGI', 'واٹر پلیٹ LD  لوکل دیگی', NULL, '0', 0, '2026-10-20 03:29:54', '2026-10-20 03:29:54', NULL, '10001262', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1263, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WP ST L D', '1', 'WATER PLATE ST LOCAL DAGI', 'واٹر پلیٹ ST لوکل دیگی', NULL, '0', 0, '2026-10-20 03:32:41', '2026-10-20 03:32:41', NULL, '10001263', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1264, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WPJ LD L', '1', 'WHEEL PLATE JAIN LD LOCAL', 'ویل پلیٹ جین LD لوکل', NULL, '0', 0, '2026-10-20 03:35:48', '2026-10-20 03:35:48', NULL, '10001264', NULL, '0', NULL, 'LD', '8541-4300', 'Standard', '0', '0', '0', 1),
(1265, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'WPJ ST L', '1', 'WHEEL PLATE JAIN ST LOCAL', 'ویل پلیٹ جین ST لوکل', NULL, '0', 0, '2026-10-20 03:37:15', '2026-10-20 03:37:15', NULL, '10001265', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1266, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'POLY 6 BB', '1', 'POLY 6 B BELT', 'پلی 6 انچ B بیلٹ', NULL, '0', 0, '2026-10-20 03:38:36', '2026-10-20 03:38:36', NULL, '10001266', NULL, '0', NULL, '6', '8541-4300', 'Standard', '0', '0', '0', 1),
(1267, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'HP 4HP L', '1', 'HEAD PLATE 4HP LOCAL', 'ہیڈ پلیٹ 4HP لوکل', NULL, '0', 0, '2026-10-20 03:40:04', '2026-10-20 03:40:04', NULL, '10001267', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1268, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'W P KM186 L', '1', 'WHEEL PULLY KM186 LOCAL', 'ویل پلی KM186 لوکل', NULL, '0', 0, '2026-10-20 04:26:45', '2026-10-20 04:26:45', NULL, '10001268', NULL, '0', NULL, 'KM186', '8541-4300', 'Standard', '0', '0', '0', 1),
(1269, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'W P ST L', '1', 'WHEEL PULLY ST LOCAL', 'ویل پلی ST لوکل', NULL, '0', 0, '2026-10-20 04:28:02', '2026-10-20 04:28:02', NULL, '10001269', NULL, '0', NULL, 'ST', '8541-4300', 'Standard', '0', '0', '0', 1),
(1270, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'ACF 6HP L', '1', 'AIR CLEANER FILTER R175 LOCAL', 'ائر کلینر فلٹر R175 لوکل', NULL, '0', 0, '2026-10-20 04:29:24', '2026-10-20 04:29:24', NULL, '10001270', NULL, '0', NULL, 'R175', '8541-4300', 'Standard', '0', '0', '0', 1),
(1271, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'ACF ST L', '1', 'AIR CLEANER FILTER 16HP LOCAL', 'ائر کلینر فلٹر 16HP لوکل', NULL, '0', 0, '2026-10-20 04:30:59', '2026-10-20 04:30:59', NULL, '10001271', NULL, '0', NULL, '16HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1272, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'CF BT LOCAL', '1', 'CHAMBER FILTER WITH TIKI LOCAL', 'چیمبر فلٹر بمہ ٹکی لوکل', NULL, '0', 0, '2026-10-20 04:33:40', '2026-10-20 04:33:40', NULL, '10001272', NULL, '0', NULL, 'TIKI', '8541-4300', 'Standard', '0', '0', '0', 1),
(1273, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'CF L BJ', '1', 'CHAMBER FILTER LOCAL B.J', 'چیمبر فلٹر لوکل باریک جالی', NULL, '0', 0, '2026-10-20 04:35:18', '2026-10-20 04:35:18', NULL, '10001273', NULL, '0', NULL, 'BJ', '8541-4300', 'Standard', '0', '0', '0', 1),
(1274, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'CF L MJ', '1', 'CHAMBER FILTER LOCAL MJ', 'چیمبر فلٹر لوکل موٹی جالی', NULL, '0', 0, '2026-10-20 04:40:35', '2026-10-20 04:40:35', NULL, '10001274', NULL, '0', NULL, 'MJ', '8541-4300', 'Standard', '0', '0', '0', 1),
(1275, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'OCF L BJ', '1', 'OIL CUPPA FILTER BJ', 'آئل کپہ فلٹر  باریک جالی', NULL, '0', 0, '2026-10-20 04:56:02', '2026-10-20 04:56:02', NULL, '10001275', NULL, '0', NULL, 'BJ', '8541-4300', 'Standard', '0', '0', '0', 1),
(1276, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'OCF L MJ', '1', 'OIL CUPPA FILTER LOCAL MJ', 'آئل کپہ فلٹر لوکل موٹی جالی', NULL, '0', 0, '2026-10-20 04:57:26', '2026-10-20 04:57:26', NULL, '10001276', NULL, '0', NULL, 'MJ', '8541-4300', 'Standard', '0', '0', '0', 1),
(1277, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'OF 6HP L', '1', 'OIL FILTER R175 LOCAL', 'آئل فلٹر R175 لوکل', NULL, '0', 0, '2026-10-20 04:58:46', '2026-10-20 04:58:46', NULL, '10001277', NULL, '0', NULL, 'R175', '8541-4300', 'Standard', '0', '0', '0', 1),
(1278, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'S 18HP L WB', '1', 'SILENCER 18HP LOCAL WITH BEND', 'سلنسر 18HP لوکل بمہ بینڈ', NULL, '0', 0, '2026-10-20 05:01:36', '2026-10-20 05:01:36', NULL, '10001278', NULL, '0', NULL, '18HP', '123456', 'Standard', '0', '0', '0', 1),
(1279, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'TF ST L C', '1', 'TENKI FILTER ST LOCAL CHURI', 'ٹینکی فلٹر ST لوکل چوری', NULL, '0', 0, '2026-10-20 05:03:30', '2026-10-20 05:03:30', NULL, '10001279', NULL, '0', NULL, 'ST', '13426', 'Standard', '0', '0', '0', 1),
(1280, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'GOV ST L NTR', '1', 'GOVERNER ST LOCAL NTR', 'گورنر ST  لوکل NTR', NULL, '0', 0, '2026-10-20 05:05:04', '2026-10-20 05:05:04', NULL, '10001280', NULL, '0', NULL, 'ST', '65434', 'Standard', '0', '0', '0', 1),
(1281, 4, '10', '3', NULL, 21, 1, 1, 'profile_only', 'AC GX200', '1', 'AIR CLEANER GX200', 'ائیر کلینر  GX200', NULL, '0', 0, '2026-10-20 05:10:07', '2026-10-20 05:10:07', NULL, '10001279', NULL, '0', NULL, 'GX200', '8409-9999', 'Standard', '0', '0', '0', 3),
(1282, 4, '10', '3', NULL, 21, 1, 1, 'profile_only', 'ARM SET GX200', '1', 'ARM SET GX200', 'گھوڑی سیٹ  GX200', NULL, '0', 0, '2026-10-20 05:14:14', '2026-10-20 05:14:14', NULL, '10001282', NULL, '0', NULL, 'GX200', '8409-9999', 'Standard', '0', '0', '0', 3),
(1283, 4, '10', '3', NULL, NULL, 1, 1, 'profile_only', 'ARM SET GX420', '1', 'ARM SET GX420', 'گھوڑی سیٹ  GX420', NULL, '0', 0, '2026-10-20 05:16:16', '2026-10-20 05:16:16', NULL, '10001283', NULL, '0', NULL, 'GX420', '8409-9999', 'Standard', '0', '0', '0', 3),
(1284, 4, '10', '3', NULL, 21, 1, 1, 'profile_only', 'BN 2INCH', '1', 'BRACKET PLUS NIPPLE 2INCH', 'بریکٹ پلس نپل  2 انچ', NULL, '0', 0, '2026-10-20 05:20:07', '2026-10-20 05:20:07', NULL, '10001284', NULL, '0', NULL, '2INCH', '8409-9999', 'Standard', '0', '0', '0', 3),
(1285, 4, '10', '3', NULL, 21, 1, 1, 'profile_only', 'BN 3INCH', '1', 'BRACKET PLUS NIPPLE 3INCH', 'بریکٹ پلس نپل  3 انچ', NULL, '0', 0, '2026-10-20 05:21:11', '2026-10-20 05:21:11', NULL, '10001285', NULL, '0', NULL, '3INCH', '8409-9999', 'Standard', '0', '0', '0', 3),
(1286, 4, '10', '3', NULL, 21, 1, 1, 'profile_only', 'BN 4INCH', '1', 'BRACKET PLUS NIPPLE 4INCH', 'بریکٹ پلس نپل  4 انچ', NULL, '0', 0, '2026-10-20 05:22:16', '2026-10-20 05:22:16', NULL, '10001286', NULL, '0', NULL, '4INCH', '8409-9999', 'Standard', '0', '0', '0', 3),
(1287, 4, '10', '3', NULL, 21, 1, 1, 'profile_only', 'BREAKER (13AMP)', '1', 'BREAKER (13AMP)', 'بریکر  13AMP', NULL, '0', 0, '2026-10-20 05:25:07', '2026-10-20 05:25:07', NULL, '10001287', NULL, '0', NULL, '13AMP', '8409-9999', 'Standard', '0', '0', '0', 3),
(1288, 4, '10', '3', NULL, 21, 1, 1, 'profile_only', 'BUTTON GX200', '1', 'BUTTON GX200', 'بٹن  GX200', NULL, '0', 0, '2026-10-20 05:28:29', '2026-10-20 05:28:29', NULL, '10001288', NULL, '0', NULL, 'GX200', '8409-9999', 'Standard', '0', '0', '0', 3),
(1289, 4, '10', '3', NULL, 21, 1, 1, 'profile_only', 'C ROD 154F 025', '1', 'CONNECTING ROD 154F (025)', 'راڈ  025 154F', NULL, '0', 0, '2026-10-20 05:38:01', '2026-10-20 05:38:01', NULL, '10001289', NULL, '0', NULL, '154F', '8409-9999', 'Standard', '0', '0', '0', 3),
(1290, 4, '10', '3', NULL, 21, 1, 1, 'profile_only', 'C ROD 154F 050', '1', 'CONNECTING ROD 154F (050)', 'راڈ  050 154F', NULL, '0', 0, '2026-10-20 05:39:59', '2026-10-20 05:39:59', NULL, '10001290', NULL, '0', NULL, '154F', '8409-9999', 'Standard', '0', '0', '0', 3),
(1291, 4, '9', '1', NULL, 2, 1, 1, 'profile_only', 'N 25HP NTR D 5MM', '1', 'NOZZLE 25HP NTR DIAMOND 5MM', 'نوزل  D NTR 5MM   25HP', NULL, '0', 0, '2026-10-20 05:58:28', '2026-10-20 05:58:28', NULL, '10001282', NULL, '0', NULL, '25HP', '54521', 'Standard', '0', '0', '0', 1),
(1292, 4, '9', '1', NULL, 2, 1, 1, 'profile_only', 'N 25HP NTR D 6MM', '1', 'NOZZLE 25HP NTR D 6MM', 'نوزل   6MM NTR D 25HP', NULL, '0', 0, '2026-10-20 06:06:06', '2026-10-20 06:06:06', NULL, '10001292', NULL, '0', NULL, '25HP', '214242', 'Standard', '0', '0', '0', 1),
(1293, 4, '9', '1', NULL, 6, 1, 1, 'profile_only', 'N 25HP TCL', '1', 'NOZZLE 25HP TCL', 'نوزل TCL 25HP', NULL, '0', 0, '2026-10-20 06:09:25', '2026-10-20 06:09:25', NULL, '10001293', NULL, '0', NULL, '25HP', '35321', 'Standard', '0', '0', '0', 1),
(1294, 4, '9', '1', NULL, 4, 1, 1, 'profile_only', 'N 6HP HB', '1', 'NOZZLE 6HP HB', 'نوزل HB 6HP', NULL, '0', 0, '2026-10-20 06:10:36', '2026-10-20 06:10:36', NULL, '10001294', NULL, '0', NULL, '6HP', '131.13532', 'Standard', '0', '0', '0', 1),
(1295, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'N 6HP IJ 1', '1', 'NOZZLE 6HP IJ 1', 'نوزل IJ 1 6HP', NULL, '0', 0, '2026-10-20 06:12:15', '2026-10-20 06:12:15', NULL, '10001295', NULL, '0', NULL, '6HP', '55465', 'Standard', '0', '0', '0', 1),
(1296, 4, '9', '1', NULL, 3, 1, 1, 'profile_only', 'N 6HP IJ F', '1', 'NOZZLE 6HP IJ F', 'نوزل F IJ 6HP', NULL, '0', 0, '2026-10-20 06:13:25', '2026-10-20 06:13:25', NULL, '10001296', NULL, '0', NULL, '6HP', '75654', 'Standard', '0', '0', '0', 1),
(1297, 4, '9', '1', NULL, 15, 1, 1, 'profile_only', 'N 6HP LFN', '1', 'NOZZLE 6HP LFN', 'نوزل LFN 6HP', NULL, '0', 0, '2026-10-20 06:18:56', '2026-10-20 06:18:56', NULL, '10001297', NULL, '0', NULL, 'R175', '2121', 'Standard', '0', '0', '0', 1),
(1298, 4, '9', '1', NULL, 2, 1, 1, 'profile_only', 'N 6HP NTR D', '1', 'NOZZLE R175 NTR DIAMOND', 'نوزل  NTR D R175', NULL, '0', 0, '2026-10-20 06:20:19', '2026-10-20 06:20:19', NULL, '10001298', NULL, '0', NULL, 'R175', '354321', 'Standard', '0', '0', '0', 1),
(1299, 4, '9', '1', NULL, 6, 1, 1, 'profile_only', 'N 6HP TCL', '1', 'NOZZLE R175 TCL', 'نوزل TCL R175', NULL, '0', 0, '2026-10-20 06:26:13', '2026-10-20 06:26:13', NULL, '10001299', NULL, '0', NULL, 'R175', '31231', 'Standard', '0', '0', '0', 1),
(1300, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'N LR4105 L', '1', 'NOZZLE LR4105 LARGE', 'نوزل LR4105 لمبی', NULL, '0', 0, '2026-10-20 06:29:16', '2026-10-20 06:29:16', NULL, '10001300', NULL, '0', NULL, 'LR4105', '3541231', 'Standard', '0', '0', '0', 1),
(1301, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'N LR4105 S', '1', 'NOZZLE LR4105  SMALL', 'نوزل LR4105 چھوٹی', NULL, '0', 0, '2026-10-20 06:32:06', '2026-10-20 06:32:06', NULL, '10001301', NULL, '0', NULL, 'LR4105', '45', 'Standard', '0', '0', '0', 1),
(1302, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'N LR4105 S', '1', 'NOZZLE LR4105  SMALL', 'نوزل LR4105 چھوٹی', NULL, '0', 0, '2026-10-20 06:32:07', '2026-10-20 06:32:07', NULL, '10001301', NULL, '0', NULL, 'LR4105', '45121', 'Standard', '0', '0', '0', 1),
(1303, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'NC 12HP', '1', 'NOZZLE CUP 12HP', 'نوزل کپ 12HP', NULL, '0', 0, '2026-10-20 06:34:40', '2026-10-20 06:34:40', NULL, '10001303', NULL, '0', NULL, '12HP', '44', 'Standard', '0', '0', '0', 1),
(1304, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'NC 12HP', '1', 'NOZZLE CUP 12HP', 'نوزل کپ 12HP', NULL, '0', 0, '2026-10-20 06:34:43', '2026-10-20 06:34:43', NULL, '10001303', NULL, '0', NULL, '12HP', '44214', 'Standard', '0', '0', '0', 1),
(1305, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'NC 16HP', '1', 'NOZZLE CUP 16HP', 'نوزل کپ 16HP', NULL, '0', 0, '2026-10-20 06:41:52', '2026-10-20 06:41:52', NULL, '10001305', NULL, '0', NULL, '16HP', '6545', 'Standard', '0', '0', '0', 1),
(1306, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'NC 18HP BC', '1', 'NOZZLE CUP 18HP BAREEK CHORI', 'نوزل کپ 18HP باریک چوری', NULL, '0', 0, '2026-10-20 06:44:27', '2026-10-20 06:44:27', NULL, '10001306', NULL, '0', NULL, '18HP', '413545', 'Standard', '0', '0', '0', 1),
(1307, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'NC 18HP MC', '1', 'NOZZLE CUP 18HP MOTI CHORI', 'نوزل کپ 18HP موٹی چوری', NULL, '0', 0, '2026-10-20 06:47:28', '2026-10-20 06:47:28', NULL, '10001307', NULL, '0', NULL, '18HP', '565451', 'Standard', '0', '0', '0', 1),
(1308, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'NC 6HP', '1', 'NOZZLE CUP R175', 'نوزل کپ 6HP', NULL, '0', 0, '2026-10-20 06:48:25', '2026-10-20 06:48:25', NULL, '10001308', NULL, '0', NULL, '6HP', '54', 'Standard', '0', '0', '0', 1),
(1309, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'NC 6HP', '1', 'NOZZLE CUP R175', 'نوزل کپ 6HP', NULL, '0', 0, '2026-10-20 06:48:28', '2026-10-20 06:48:28', NULL, '10001308', NULL, '0', NULL, '6HP', '544241', 'Standard', '0', '0', '0', 1),
(1310, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OC 495', '1', 'OIL CUPPA 495', 'آئل کپہ 495', NULL, '0', 0, '2026-10-20 06:52:46', '2026-10-20 06:52:46', NULL, '10001310', NULL, '0', NULL, '495', '53351', 'Standard', '0', '0', '0', 1),
(1311, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OC K4100', '1', 'OIL CUPPA K4100', 'آئل کپہ K4100', NULL, '0', 0, '2026-10-20 06:55:08', '2026-10-20 06:55:08', NULL, '10001311', NULL, '0', NULL, 'K4100', '5454', 'Standard', '0', '0', '0', 1),
(1312, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OC SD1120', '1', 'OIL CUPPA SD1120', 'آئل کپہ SD1120', NULL, '0', 0, '2026-10-20 06:56:56', '2026-10-20 06:56:56', NULL, '10001312', NULL, '0', NULL, 'SD1120', '5452312', 'Standard', '0', '0', '0', 1),
(1313, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OC SD1125', '1', 'OIL CUPPA SD1125', 'آئل کپہ SD1125', NULL, '0', 0, '2026-10-20 06:59:26', '2026-10-20 06:59:26', NULL, '10001313', NULL, '0', NULL, 'SD1125', '45346541', 'Standard', '0', '0', '0', 1),
(1314, 4, '9', '1', NULL, 1, 1, 1, 'profile_only', 'OC ST NTR', '1', 'OIL CUPPA ST NTR', 'آئل کپہ NTR ST', NULL, '0', 0, '2026-10-20 07:00:23', '2026-10-20 07:00:23', NULL, '10001314', NULL, '0', NULL, '16HP', '1321', 'Standard', '0', '0', '0', 1),
(1315, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OC ST S', '1', 'OIL CUPPA ST SILVER', 'آئل کپہ ST سلور', NULL, '0', 0, '2026-10-20 07:01:41', '2026-10-20 07:01:41', NULL, '10001315', NULL, '0', NULL, '16HP', '545514', 'Standard', '0', '0', '0', 1),
(1316, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OC ZH1115', '1', 'OIL CUPPA ZH1115', 'آئل کپہ ZH1115', NULL, '0', 0, '2026-10-20 07:03:07', '2026-10-20 07:03:07', NULL, '10001316', NULL, '0', NULL, 'ZH1115', '135454', 'Standard', '0', '0', '0', 1),
(1317, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OG 10HP', '1', 'OIL GUAGE 10HP', 'آئل گیج 10HP', NULL, '0', 0, '2026-10-20 07:15:43', '2026-10-20 07:15:43', NULL, '10001317', NULL, '0', NULL, '10HP', '456451', 'Standard', '0', '0', '0', 1),
(1318, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OG 12HP', '1', 'OIL GUAGE 12HP', 'آئل گیج 12hp', NULL, '0', 0, '2026-10-20 07:17:58', '2026-10-20 07:17:58', NULL, '10001318', NULL, '0', NULL, '12hp', '564152', 'Standard', '0', '0', '0', 1),
(1319, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OG 25LD', '1', 'OIL GUAGE 25LD', 'آئل گیج 25LD', NULL, '0', 0, '2026-10-20 07:19:29', '2026-10-20 07:19:29', NULL, '10001319', NULL, '0', NULL, '25LD', '13542', 'Standard', '0', '0', '0', 1),
(1320, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OG 295', '1', 'OIL GUAGE 295', 'آئل گیج 295', NULL, '0', 0, '2026-10-20 07:20:20', '2026-10-20 07:20:20', NULL, '10001320', NULL, '0', NULL, '295', '135412', 'Standard', '0', '0', '0', 1),
(1321, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OG 295', '1', 'OIL GUAGE 295', 'آئل گیج 295', NULL, '0', 0, '2026-10-20 08:55:59', '2026-10-20 08:55:59', NULL, '10001321', NULL, '0', NULL, '295', '8541-4300', 'Standard', '0', '0', '0', 1),
(1322, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OG 4HP L P', '1', 'OIL GUAGE 4HP LOCAL PLASTIC', 'آئل گیج 4HP لوکل پلاسٹک', NULL, '0', 0, '2026-10-20 08:58:20', '2026-10-20 08:58:20', NULL, '10001322', NULL, '0', NULL, '4HP', '8541-4300', 'Standard', '0', '0', '0', 1),
(1323, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'OG 4HP L S', '1', 'OIL GUAGE  4HP LOCAL SILVER', 'آئل گیج 4HP لوکل سلور', NULL, '0', 0, '2026-10-20 09:04:48', '2026-10-20 09:04:48', NULL, '10001323', NULL, '0', NULL, '4HP', '6545', 'Standard', '0', '0', '0', 1),
(1324, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'OG 8HP', '1', 'OIL GUAGE 8HP', 'آئل گیج 8hp', NULL, '0', 0, '2026-10-20 09:05:44', '2026-10-20 09:05:44', NULL, '10001324', NULL, '0', NULL, '8hp', '3744', 'Standard', '0', '0', '0', 1),
(1325, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'OG 8HP', '1', 'OIL GUAGE 8HP', 'آئل گیج 8hp', NULL, '0', 0, '2026-10-20 09:05:46', '2026-10-20 09:05:46', NULL, '10001324', NULL, '0', NULL, '8hp', '37444', 'Standard', '0', '0', '0', 1),
(1326, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'OG DT LOCAL', '1', 'OIL GUAGE DT LOCAL', 'آئل گیج DT لوکل', NULL, '0', 0, '2026-10-20 09:06:56', '2026-10-20 09:06:56', NULL, '10001326', NULL, '0', NULL, 'DT', '5445', 'Standard', '0', '0', '0', 1),
(1327, 4, '9', '1', NULL, 22, 1, 1, 'profile_only', 'OG KM186 L', '1', 'OIL GUAGE KM186 LOCAL', 'آئل گیج KM186 لوکل', NULL, '0', 0, '2026-10-20 09:08:05', '2026-10-20 09:08:05', NULL, '10001327', NULL, '0', NULL, 'KM186', '53521', 'Standard', '0', '0', '0', 1),
(1328, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OG 4HP', '1', 'OIL GUAGE 4HP', 'آئل گیج 4HP', NULL, '0', 0, '2026-10-20 09:09:21', '2026-10-20 09:09:21', NULL, '10001328', NULL, '0', NULL, '4HP', '6546', 'Standard', '0', '0', '0', 1),
(1329, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OG 6HP', '1', 'OIL GUAGE 6HP', 'آئل گیج 6HP', NULL, '0', 0, '2026-10-20 09:10:15', '2026-10-20 09:10:15', NULL, '10001329', NULL, '0', NULL, '6HP', '4', 'Standard', '0', '0', '0', 1),
(1330, 4, '9', '1', NULL, 21, 1, 1, 'profile_only', 'OG 6HP', '1', 'OIL GUAGE 6HP', 'آئل گیج 6HP', NULL, '0', 0, '2026-10-20 09:10:18', '2026-10-20 09:10:18', NULL, '10001329', NULL, '0', NULL, '6HP', '4444', 'Standard', '0', '0', '0', 1);

-- --------------------------------------------------------

--
-- Table structure for table `product_boms`
--

CREATE TABLE `product_boms` (
  `id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `part_id` bigint UNSIGNED NOT NULL,
  `qty_per_unit` decimal(12,3) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `product_booking_items`
--

CREATE TABLE `product_booking_items` (
  `id` bigint UNSIGNED NOT NULL,
  `booking_id` bigint UNSIGNED NOT NULL,
  `invoice_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `product_id` bigint UNSIGNED DEFAULT NULL,
  `watt` decimal(10,2) NOT NULL DEFAULT '0.00',
  `stock` decimal(12,2) NOT NULL DEFAULT '0.00',
  `price_level` decimal(12,2) NOT NULL DEFAULT '0.00',
  `sales_price` decimal(12,2) NOT NULL DEFAULT '0.00',
  `sales_qty` decimal(12,2) NOT NULL DEFAULT '0.00',
  `delivered_qty` decimal(12,2) NOT NULL DEFAULT '0.00',
  `retail_price` decimal(12,2) NOT NULL DEFAULT '0.00',
  `discount_percent` decimal(15,2) NOT NULL DEFAULT '0.00',
  `discount_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `discount_type` enum('percent','pkr') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'percent',
  `amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `product_booking_items`
--

INSERT INTO `product_booking_items` (`id`, `booking_id`, `invoice_no`, `branch_id`, `warehouse_id`, `product_id`, `watt`, `stock`, `price_level`, `sales_price`, `sales_qty`, `delivered_qty`, `retail_price`, `discount_percent`, `discount_amount`, `discount_type`, `amount`, `created_at`, `updated_at`) VALUES
(49, 24, 'BINV-0023', 4, 7, 454, 645.00, 0.00, 0.00, 0.00, 50.00, 0.00, 45.00, 0.00, 0.00, 'percent', 1451250.00, '2026-10-20 02:21:14', '2026-10-20 02:21:14'),
(50, 25, 'BINV-0024', 4, 2, 6, 0.00, 0.00, 0.00, 0.00, 5.00, 0.00, 2000.00, 0.00, 0.00, 'percent', 10000.00, '2026-10-20 09:04:16', '2026-10-20 09:04:16');

-- --------------------------------------------------------

--
-- Table structure for table `product_discounts`
--

CREATE TABLE `product_discounts` (
  `id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `actual_price` decimal(10,2) DEFAULT NULL,
  `discount_percentage` decimal(15,2) NOT NULL DEFAULT '0.00',
  `discount_amount` decimal(10,2) DEFAULT NULL,
  `final_price` decimal(10,2) NOT NULL,
  `total_discount` decimal(15,2) NOT NULL DEFAULT '0.00',
  `date` date DEFAULT NULL,
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `product_type`
--

CREATE TABLE `product_type` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `product_types`
--

CREATE TABLE `product_types` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `product_types`
--

INSERT INTO `product_types` (`id`, `name`, `created_at`, `updated_at`) VALUES
(1, 'Peter Parts', '2026-09-28 08:38:02', '2026-09-28 08:38:02'),
(2, 'SOLAR PANEL', '2026-10-05 09:30:37', '2026-10-05 09:30:37'),
(3, 'GENERATOR PARTS', '2026-10-13 08:18:40', '2026-10-13 08:18:40');

-- --------------------------------------------------------

--
-- Table structure for table `purchases`
--

CREATE TABLE `purchases` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `vendor_id` bigint UNSIGNED DEFAULT NULL,
  `vendor_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `purchase_date` date DEFAULT NULL,
  `invoice_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `purchase_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'standard',
  `note` text COLLATE utf8mb4_unicode_ci,
  `transport_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `subtotal` decimal(12,2) NOT NULL DEFAULT '0.00',
  `discount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `extra_cost` decimal(12,2) NOT NULL DEFAULT '0.00',
  `net_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `paid_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `due_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `status_purchase` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `purchase_items`
--

CREATE TABLE `purchase_items` (
  `id` bigint UNSIGNED NOT NULL,
  `purchase_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `color` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `unit` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `price` decimal(12,2) NOT NULL DEFAULT '0.00',
  `item_discount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `qty` int NOT NULL DEFAULT '0',
  `packing_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `packing_qty` decimal(15,2) DEFAULT NULL,
  `item_per_piece` decimal(15,2) DEFAULT NULL,
  `loose_piece` decimal(15,2) DEFAULT NULL,
  `line_total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `purchase_orders`
--

CREATE TABLE `purchase_orders` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `vendor_id` bigint UNSIGNED NOT NULL,
  `po_number` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_date` date NOT NULL,
  `expected_date` date DEFAULT NULL,
  `note` text COLLATE utf8mb4_unicode_ci,
  `total_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `created_by` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `purchase_order_items`
--

CREATE TABLE `purchase_order_items` (
  `id` bigint UNSIGNED NOT NULL,
  `purchase_order_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `color` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `qty` decimal(12,2) NOT NULL,
  `received_qty` decimal(12,2) NOT NULL DEFAULT '0.00',
  `unit_price` decimal(12,2) NOT NULL DEFAULT '0.00',
  `line_total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `unit` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `purchase_returns`
--

CREATE TABLE `purchase_returns` (
  `id` bigint UNSIGNED NOT NULL,
  `vendor_id` bigint UNSIGNED NOT NULL,
  `purchase_id` bigint UNSIGNED DEFAULT NULL,
  `return_invoice` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `return_date` date NOT NULL,
  `return_reason` text COLLATE utf8mb4_unicode_ci,
  `transport` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `driver_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `delivery_person` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `bill_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `item_discount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `extra_discount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `net_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `paid` decimal(12,2) NOT NULL DEFAULT '0.00',
  `balance` decimal(12,2) NOT NULL DEFAULT '0.00',
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `purchase_return_items`
--

CREATE TABLE `purchase_return_items` (
  `id` bigint UNSIGNED NOT NULL,
  `purchase_return_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `unit` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `qty` int NOT NULL DEFAULT '0',
  `price` decimal(12,2) NOT NULL DEFAULT '0.00',
  `item_discount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `line_total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `receipts_vouchers`
--

CREATE TABLE `receipts_vouchers` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `rvid` text COLLATE utf8mb4_unicode_ci,
  `receipt_date` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `entry_date` text COLLATE utf8mb4_unicode_ci,
  `type` text COLLATE utf8mb4_unicode_ci,
  `party_id` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tel` text COLLATE utf8mb4_unicode_ci,
  `party_amount` text COLLATE utf8mb4_unicode_ci,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `narration_id` text COLLATE utf8mb4_unicode_ci,
  `reference_no` text COLLATE utf8mb4_unicode_ci,
  `booking_id` bigint UNSIGNED DEFAULT NULL,
  `sale_id` bigint DEFAULT NULL COMMENT 'Foreign key to sales table',
  `row_account_head` text COLLATE utf8mb4_unicode_ci,
  `row_account_id` text COLLATE utf8mb4_unicode_ci,
  `discount_value` text COLLATE utf8mb4_unicode_ci,
  `kg` text COLLATE utf8mb4_unicode_ci,
  `rate` text COLLATE utf8mb4_unicode_ci,
  `amount` text COLLATE utf8mb4_unicode_ci,
  `total_amount` text COLLATE utf8mb4_unicode_ci,
  `processed` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id`, `name`, `guard_name`, `created_at`, `updated_at`) VALUES
(1, 'super admin', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(2, 'branch manager', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(3, 'manager', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(4, 'store incharge', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(5, 'sales staff', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(6, 'staff', 'web', '2026-09-28 05:09:15', '2026-09-28 05:09:15'),
(7, 'accountant', 'web', '2026-09-28 05:09:16', '2026-09-28 05:09:16'),
(8, 'branch', 'web', '2026-09-28 07:28:54', '2026-09-28 07:28:54');

-- --------------------------------------------------------

--
-- Table structure for table `role_has_permissions`
--

CREATE TABLE `role_has_permissions` (
  `permission_id` bigint UNSIGNED NOT NULL,
  `role_id` bigint UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `role_has_permissions`
--

INSERT INTO `role_has_permissions` (`permission_id`, `role_id`) VALUES
(1, 1),
(2, 1),
(3, 1),
(4, 1),
(5, 1),
(6, 1),
(7, 1),
(8, 1),
(9, 1),
(10, 1),
(11, 1),
(12, 1),
(13, 1),
(14, 1),
(15, 1),
(16, 1),
(17, 1),
(18, 1),
(19, 1),
(20, 1),
(21, 1),
(22, 1),
(23, 1),
(24, 1),
(25, 1),
(26, 1),
(27, 1),
(28, 1),
(29, 1),
(30, 1),
(31, 1),
(32, 1),
(33, 1),
(34, 1),
(35, 1),
(36, 1),
(37, 1),
(38, 1),
(39, 1),
(40, 1),
(41, 1),
(42, 1),
(43, 1),
(44, 1),
(45, 1),
(46, 1),
(47, 1),
(48, 1),
(49, 1),
(50, 1),
(51, 1),
(52, 1),
(53, 1),
(54, 1),
(55, 1),
(56, 1),
(57, 1),
(58, 1),
(59, 1),
(60, 1),
(61, 1),
(62, 1),
(63, 1),
(64, 1),
(65, 1),
(66, 1),
(67, 1),
(68, 1),
(69, 1),
(70, 1),
(71, 1),
(72, 1),
(73, 1),
(74, 1),
(75, 1),
(76, 1),
(77, 1),
(78, 1),
(79, 1),
(80, 1),
(81, 1),
(82, 1),
(83, 1),
(84, 1),
(85, 1),
(86, 1),
(87, 1),
(88, 1),
(89, 1),
(90, 1),
(91, 1),
(92, 1),
(93, 1),
(94, 1),
(95, 1),
(96, 1),
(97, 1),
(98, 1),
(99, 1),
(100, 1),
(101, 1),
(102, 1),
(103, 1),
(104, 1),
(105, 1),
(106, 1),
(107, 1),
(108, 1),
(109, 1),
(110, 1),
(111, 1),
(112, 1),
(113, 1),
(114, 1),
(115, 1),
(116, 1),
(117, 1),
(118, 1),
(119, 1),
(120, 1),
(121, 1),
(122, 1),
(123, 1),
(124, 1),
(125, 1),
(126, 1),
(127, 1),
(128, 1),
(129, 1),
(130, 1),
(131, 1),
(132, 1),
(133, 1),
(134, 1),
(135, 1),
(136, 1),
(137, 1),
(138, 1),
(139, 1),
(140, 1),
(141, 1),
(142, 1),
(143, 1),
(144, 1),
(145, 1),
(146, 1),
(147, 1),
(148, 1),
(149, 1),
(150, 1),
(151, 1),
(152, 1),
(153, 1),
(154, 1),
(155, 1),
(156, 1),
(157, 1),
(158, 1),
(159, 1),
(160, 1),
(161, 1),
(162, 1),
(163, 1),
(164, 1),
(165, 1),
(166, 1),
(167, 1),
(168, 1),
(169, 1),
(170, 1),
(171, 1),
(172, 1),
(173, 1),
(174, 1),
(175, 1),
(176, 1),
(177, 1),
(178, 1),
(179, 1),
(1, 2),
(2, 2),
(3, 2),
(4, 2),
(5, 2),
(6, 2),
(7, 2),
(8, 2),
(9, 2),
(11, 2),
(12, 2),
(13, 2),
(14, 2),
(15, 2),
(16, 2),
(17, 2),
(18, 2),
(19, 2),
(20, 2),
(21, 2),
(22, 2),
(23, 2),
(24, 2),
(25, 2),
(26, 2),
(27, 2),
(28, 2),
(29, 2),
(30, 2),
(31, 2),
(32, 2),
(33, 2),
(34, 2),
(35, 2),
(36, 2),
(37, 2),
(38, 2),
(39, 2),
(40, 2),
(41, 2),
(42, 2),
(43, 2),
(44, 2),
(45, 2),
(46, 2),
(47, 2),
(48, 2),
(49, 2),
(50, 2),
(51, 2),
(52, 2),
(53, 2),
(54, 2),
(55, 2),
(56, 2),
(57, 2),
(58, 2),
(60, 2),
(61, 2),
(62, 2),
(63, 2),
(64, 2),
(65, 2),
(66, 2),
(67, 2),
(68, 2),
(69, 2),
(70, 2),
(71, 2),
(72, 2),
(73, 2),
(74, 2),
(75, 2),
(77, 2),
(78, 2),
(79, 2),
(80, 2),
(81, 2),
(82, 2),
(83, 2),
(84, 2),
(85, 2),
(86, 2),
(87, 2),
(88, 2),
(89, 2),
(90, 2),
(91, 2),
(92, 2),
(94, 2),
(95, 2),
(96, 2),
(97, 2),
(99, 2),
(100, 2),
(101, 2),
(102, 2),
(103, 2),
(104, 2),
(105, 2),
(106, 2),
(107, 2),
(108, 2),
(110, 2),
(111, 2),
(112, 2),
(113, 2),
(114, 2),
(115, 2),
(116, 2),
(117, 2),
(118, 2),
(119, 2),
(120, 2),
(121, 2),
(122, 2),
(123, 2),
(124, 2),
(125, 2),
(126, 2),
(127, 2),
(128, 2),
(129, 2),
(132, 2),
(133, 2),
(134, 2),
(135, 2),
(136, 2),
(137, 2),
(138, 2),
(139, 2),
(141, 2),
(142, 2),
(143, 2),
(144, 2),
(145, 2),
(146, 2),
(147, 2),
(148, 2),
(149, 2),
(150, 2),
(151, 2),
(152, 2),
(153, 2),
(154, 2),
(155, 2),
(156, 2),
(157, 2),
(158, 2),
(159, 2),
(160, 2),
(161, 2),
(162, 2),
(163, 2),
(164, 2),
(165, 2),
(166, 2),
(178, 2),
(179, 2),
(1, 3),
(2, 3),
(3, 3),
(5, 3),
(6, 3),
(7, 3),
(8, 3),
(9, 3),
(11, 3),
(12, 3),
(13, 3),
(14, 3),
(16, 3),
(17, 3),
(18, 3),
(20, 3),
(21, 3),
(22, 3),
(24, 3),
(25, 3),
(26, 3),
(28, 3),
(29, 3),
(30, 3),
(32, 3),
(33, 3),
(34, 3),
(35, 3),
(37, 3),
(38, 3),
(39, 3),
(41, 3),
(42, 3),
(43, 3),
(45, 3),
(46, 3),
(47, 3),
(49, 3),
(50, 3),
(51, 3),
(52, 3),
(54, 3),
(55, 3),
(56, 3),
(57, 3),
(58, 3),
(61, 3),
(62, 3),
(63, 3),
(64, 3),
(65, 3),
(66, 3),
(67, 3),
(68, 3),
(70, 3),
(71, 3),
(72, 3),
(73, 3),
(75, 3),
(77, 3),
(78, 3),
(79, 3),
(81, 3),
(82, 3),
(83, 3),
(84, 3),
(86, 3),
(87, 3),
(89, 3),
(90, 3),
(91, 3),
(94, 3),
(95, 3),
(96, 3),
(99, 3),
(100, 3),
(101, 3),
(102, 3),
(103, 3),
(104, 3),
(106, 3),
(107, 3),
(108, 3),
(110, 3),
(111, 3),
(112, 3),
(113, 3),
(115, 3),
(116, 3),
(117, 3),
(119, 3),
(120, 3),
(121, 3),
(123, 3),
(124, 3),
(126, 3),
(127, 3),
(129, 3),
(132, 3),
(133, 3),
(134, 3),
(136, 3),
(137, 3),
(138, 3),
(139, 3),
(141, 3),
(142, 3),
(143, 3),
(144, 3),
(145, 3),
(146, 3),
(147, 3),
(148, 3),
(149, 3),
(150, 3),
(152, 3),
(154, 3),
(155, 3),
(156, 3),
(157, 3),
(158, 3),
(160, 3),
(161, 3),
(162, 3),
(164, 3),
(165, 3),
(166, 3),
(178, 3),
(1, 4),
(28, 4),
(32, 4),
(37, 4),
(38, 4),
(39, 4),
(41, 4),
(42, 4),
(43, 4),
(45, 4),
(46, 4),
(47, 4),
(49, 4),
(50, 4),
(54, 4),
(56, 4),
(61, 4),
(64, 4),
(75, 4),
(89, 4),
(94, 4),
(95, 4),
(96, 4),
(99, 4),
(100, 4),
(101, 4),
(102, 4),
(103, 4),
(104, 4),
(106, 4),
(107, 4),
(108, 4),
(139, 4),
(145, 4),
(146, 4),
(148, 4),
(149, 4),
(152, 4),
(154, 4),
(155, 4),
(178, 4),
(1, 5),
(45, 5),
(46, 5),
(49, 5),
(50, 5),
(51, 5),
(52, 5),
(54, 5),
(55, 5),
(56, 5),
(57, 5),
(58, 5),
(61, 5),
(62, 5),
(64, 5),
(66, 5),
(67, 5),
(68, 5),
(70, 5),
(72, 5),
(73, 5),
(75, 5),
(142, 5),
(143, 5),
(148, 5),
(149, 5),
(154, 5),
(155, 5),
(156, 5),
(160, 5),
(178, 5),
(1, 6),
(45, 6),
(46, 6),
(49, 6),
(50, 6),
(51, 6),
(52, 6),
(54, 6),
(55, 6),
(56, 6),
(57, 6),
(58, 6),
(61, 6),
(62, 6),
(64, 6),
(66, 6),
(67, 6),
(68, 6),
(70, 6),
(72, 6),
(73, 6),
(75, 6),
(142, 6),
(143, 6),
(148, 6),
(149, 6),
(154, 6),
(155, 6),
(156, 6),
(160, 6),
(178, 6),
(1, 7),
(28, 7),
(32, 7),
(50, 7),
(54, 7),
(66, 7),
(70, 7),
(72, 7),
(73, 7),
(77, 7),
(81, 7),
(82, 7),
(83, 7),
(84, 7),
(110, 7),
(111, 7),
(112, 7),
(113, 7),
(114, 7),
(115, 7),
(116, 7),
(117, 7),
(118, 7),
(119, 7),
(120, 7),
(121, 7),
(122, 7),
(123, 7),
(124, 7),
(125, 7),
(126, 7),
(127, 7),
(129, 7),
(130, 7),
(132, 7),
(133, 7),
(134, 7),
(136, 7),
(137, 7),
(138, 7),
(141, 7),
(142, 7),
(143, 7),
(144, 7),
(178, 7),
(1, 8),
(2, 8),
(3, 8),
(4, 8),
(5, 8),
(6, 8),
(7, 8),
(8, 8),
(9, 8),
(10, 8),
(11, 8),
(24, 8),
(25, 8),
(26, 8),
(27, 8),
(28, 8),
(29, 8),
(30, 8),
(31, 8),
(32, 8),
(33, 8),
(34, 8),
(35, 8),
(36, 8),
(37, 8),
(38, 8),
(39, 8),
(40, 8),
(41, 8),
(42, 8),
(43, 8),
(44, 8),
(45, 8),
(46, 8),
(47, 8),
(48, 8),
(49, 8),
(50, 8),
(51, 8),
(52, 8),
(53, 8),
(54, 8),
(55, 8),
(56, 8),
(57, 8),
(58, 8),
(59, 8),
(60, 8),
(61, 8),
(62, 8),
(63, 8),
(64, 8),
(65, 8),
(68, 8),
(70, 8),
(71, 8),
(73, 8),
(74, 8),
(75, 8),
(76, 8),
(79, 8),
(81, 8),
(86, 8),
(87, 8),
(88, 8),
(89, 8),
(90, 8),
(91, 8),
(92, 8),
(93, 8),
(94, 8),
(95, 8),
(96, 8),
(97, 8),
(98, 8),
(100, 8),
(101, 8),
(102, 8),
(103, 8),
(104, 8),
(105, 8),
(106, 8),
(107, 8),
(108, 8),
(109, 8),
(113, 8),
(117, 8),
(121, 8),
(126, 8),
(127, 8),
(128, 8),
(129, 8),
(130, 8),
(131, 8),
(133, 8),
(134, 8),
(135, 8),
(136, 8),
(137, 8),
(138, 8),
(147, 8),
(148, 8),
(149, 8),
(150, 8),
(151, 8),
(152, 8),
(153, 8),
(155, 8),
(156, 8),
(157, 8),
(158, 8),
(159, 8),
(160, 8),
(161, 8),
(162, 8),
(163, 8),
(164, 8),
(165, 8),
(166, 8),
(167, 8),
(172, 8),
(174, 8),
(175, 8),
(176, 8),
(177, 8),
(178, 8);

-- --------------------------------------------------------

--
-- Table structure for table `sales`
--

CREATE TABLE `sales` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL DEFAULT '1',
  `booking_id` bigint UNSIGNED DEFAULT NULL COMMENT 'FK to product bookings - tracks source booking for this sale',
  `invoice_no` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `manual_invoice` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `party_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customer_id` bigint UNSIGNED DEFAULT NULL,
  `salesman_id` bigint UNSIGNED DEFAULT NULL,
  `sub_customer` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `filer_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` text COLLATE utf8mb4_unicode_ci,
  `tel` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `quantity` text COLLATE utf8mb4_unicode_ci,
  `sub_total1` decimal(12,2) NOT NULL DEFAULT '0.00',
  `sub_total2` decimal(12,2) NOT NULL DEFAULT '0.00',
  `discount_percent` decimal(15,2) NOT NULL DEFAULT '0.00',
  `discount_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `additional_discount` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'Extra discount on order level',
  `extra_charges` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'Additional charges (shipping, tax, etc)',
  `previous_balance` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_balance` decimal(12,2) NOT NULL DEFAULT '0.00',
  `receipt1` decimal(12,2) NOT NULL DEFAULT '0.00',
  `receipt2` decimal(12,2) NOT NULL DEFAULT '0.00',
  `final_balance1` decimal(12,2) NOT NULL DEFAULT '0.00',
  `final_balance2` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_net` decimal(8,2) DEFAULT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'posted' COMMENT 'Sale status: draft, posted, completed',
  `is_posted` tinyint(1) NOT NULL DEFAULT '0',
  `posted_at` timestamp NULL DEFAULT NULL,
  `finalized_at` timestamp NULL DEFAULT NULL,
  `finalized_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sales`
--

INSERT INTO `sales` (`id`, `branch_id`, `booking_id`, `invoice_no`, `manual_invoice`, `party_type`, `customer_id`, `salesman_id`, `sub_customer`, `filer_type`, `address`, `tel`, `remarks`, `quantity`, `sub_total1`, `sub_total2`, `discount_percent`, `discount_amount`, `additional_discount`, `extra_charges`, `previous_balance`, `total_balance`, `receipt1`, `receipt2`, `final_balance1`, `final_balance2`, `total_net`, `status`, `is_posted`, `posted_at`, `finalized_at`, `finalized_by`, `created_at`, `updated_at`) VALUES
(20, 4, NULL, 'INV-0020', NULL, 'credit', 109, NULL, NULL, NULL, 'SARGODHA', NULL, NULL, NULL, 34900.00, 34900.00, 0.00, 0.00, 0.00, 0.00, 0.00, 34900.00, 0.00, 0.00, 0.00, 0.00, 34900.00, 'posted', 0, NULL, NULL, NULL, '2026-10-14 10:04:50', '2026-10-21 02:26:21'),
(24, 4, NULL, 'INV-0024', NULL, 'credit', 1, NULL, NULL, NULL, 'DASKA', '03006427751', NULL, NULL, 29000.00, 29000.00, 0.00, 0.00, 0.00, 0.00, 228500.01, 257500.01, 0.00, 0.00, 0.00, 0.00, 29000.00, 'posted', 0, NULL, NULL, NULL, '2026-10-21 02:29:57', '2026-10-21 02:29:57');

-- --------------------------------------------------------

--
-- Table structure for table `sales_officers`
--

CREATE TABLE `sales_officers` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_urdu` text COLLATE utf8mb4_unicode_ci,
  `mobile` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sales_officers`
--

INSERT INTO `sales_officers` (`id`, `branch_id`, `name`, `name_urdu`, `mobile`, `created_at`, `updated_at`) VALUES
(34, 4, 'muhammad uzair', 'uzair', '03123456789', '2026-10-14 06:25:47', '2026-10-14 06:25:47');

-- --------------------------------------------------------

--
-- Table structure for table `sales_returns`
--

CREATE TABLE `sales_returns` (
  `id` bigint UNSIGNED NOT NULL,
  `sale_id` bigint UNSIGNED NOT NULL,
  `customer` text COLLATE utf8mb4_unicode_ci,
  `reference` text COLLATE utf8mb4_unicode_ci,
  `product` text COLLATE utf8mb4_unicode_ci,
  `product_code` text COLLATE utf8mb4_unicode_ci,
  `brand` text COLLATE utf8mb4_unicode_ci,
  `unit` text COLLATE utf8mb4_unicode_ci,
  `per_price` text COLLATE utf8mb4_unicode_ci,
  `per_discount` text COLLATE utf8mb4_unicode_ci,
  `qty` text COLLATE utf8mb4_unicode_ci,
  `per_total` text COLLATE utf8mb4_unicode_ci,
  `total_amount_Words` text COLLATE utf8mb4_unicode_ci,
  `total_bill_amount` text COLLATE utf8mb4_unicode_ci,
  `total_extradiscount` text COLLATE utf8mb4_unicode_ci,
  `total_net` text COLLATE utf8mb4_unicode_ci,
  `cash` text COLLATE utf8mb4_unicode_ci,
  `card` text COLLATE utf8mb4_unicode_ci,
  `change` text COLLATE utf8mb4_unicode_ci,
  `color` text COLLATE utf8mb4_unicode_ci,
  `total_items` text COLLATE utf8mb4_unicode_ci,
  `return_note` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sale_items`
--

CREATE TABLE `sale_items` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL DEFAULT '1',
  `invoice_no` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sale_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `delivery_location_type` enum('warehouse','branch') COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'warehouse = warehouse delivery, branch = branch/shop delivery',
  `product_id` bigint UNSIGNED DEFAULT NULL,
  `watt` decimal(10,2) NOT NULL DEFAULT '0.00',
  `stock` decimal(12,2) NOT NULL DEFAULT '0.00',
  `price_level` decimal(12,2) NOT NULL DEFAULT '0.00',
  `sales_price` decimal(12,2) NOT NULL DEFAULT '0.00',
  `sales_qty` decimal(12,2) NOT NULL DEFAULT '0.00',
  `retail_price` decimal(12,2) NOT NULL DEFAULT '0.00',
  `discount_percent` decimal(15,2) NOT NULL DEFAULT '0.00',
  `discount_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `ready_for_delivery` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sale_items`
--

INSERT INTO `sale_items` (`id`, `branch_id`, `invoice_no`, `sale_id`, `warehouse_id`, `delivery_location_type`, `product_id`, `watt`, `stock`, `price_level`, `sales_price`, `sales_qty`, `retail_price`, `discount_percent`, `discount_amount`, `amount`, `ready_for_delivery`, `created_at`, `updated_at`) VALUES
(69, 4, 'INV-0020', 20, 2, 'warehouse', 841, 0.00, 0.00, 0.00, 0.00, 5.00, 5800.00, 0.00, 0.00, 29000.00, 0, '2026-10-21 02:26:21', '2026-10-21 02:26:21'),
(70, 4, 'INV-0020', 20, 2, 'warehouse', 1, 0.00, 0.00, 0.00, 0.00, 5.00, 950.00, 0.00, 0.00, 4750.00, 0, '2026-10-21 02:26:21', '2026-10-21 02:26:21'),
(71, 4, 'INV-0020', 20, 2, 'warehouse', 107, 0.00, 0.00, 0.00, 0.00, 5.00, 140.00, 0.00, 0.00, 700.00, 0, '2026-10-21 02:26:21', '2026-10-21 02:26:21'),
(72, 4, 'INV-0020', 20, 2, 'warehouse', 1073, 0.00, 0.00, 0.00, 0.00, 5.00, 90.00, 0.00, 0.00, 450.00, 0, '2026-10-21 02:26:21', '2026-10-21 02:26:21'),
(73, 4, 'INV-0024', 24, 2, NULL, 3, 0.00, 0.00, 0.00, 0.00, 10.00, 900.00, 0.00, 0.00, 9000.00, 0, '2026-10-21 02:29:57', '2026-10-21 02:29:57'),
(74, 4, 'INV-0024', 24, 2, NULL, 84, 0.00, 0.00, 0.00, 0.00, 100.00, 20.00, 0.00, 0.00, 2000.00, 0, '2026-10-21 02:29:57', '2026-10-21 02:29:57'),
(75, 4, 'INV-0024', 24, 2, NULL, 797, 0.00, 0.00, 0.00, 0.00, 200.00, 90.00, 0.00, 0.00, 18000.00, 0, '2026-10-21 02:29:57', '2026-10-21 02:29:57');

-- --------------------------------------------------------

--
-- Table structure for table `sale_postings`
--

CREATE TABLE `sale_postings` (
  `id` bigint UNSIGNED NOT NULL,
  `sale_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `qty` int NOT NULL DEFAULT '0',
  `source_type` enum('branch','warehouse') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'branch',
  `source_id` bigint UNSIGNED DEFAULT NULL,
  `status` enum('pending','processed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sale_settings`
--

CREATE TABLE `sale_settings` (
  `id` bigint UNSIGNED NOT NULL,
  `show_gst` tinyint(1) NOT NULL DEFAULT '1',
  `show_line_discount` tinyint(1) NOT NULL DEFAULT '1',
  `show_overall_discount` tinyint(1) NOT NULL DEFAULT '1',
  `show_watt` tinyint(1) NOT NULL DEFAULT '0',
  `warehouse_mode` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'global',
  `invoice_logo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `invoice_company_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT 'GLC',
  `invoice_tagline` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT 'Long Life Accessories',
  `invoice_sub_description` text COLLATE utf8mb4_unicode_ci,
  `invoice_contacts_left` text COLLATE utf8mb4_unicode_ci,
  `invoice_contacts_right` text COLLATE utf8mb4_unicode_ci,
  `invoice_primary_color` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT '#c23321',
  `invoice_text_color` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT '#000000',
  `invoice_terms_notes` text COLLATE utf8mb4_unicode_ci,
  `invoice_branch_1` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `invoice_branch_2` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `invoice_footer_credit` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `invoice_min_rows` int NOT NULL DEFAULT '16',
  `invoice_show_watermark` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sale_settings`
--

INSERT INTO `sale_settings` (`id`, `show_gst`, `show_line_discount`, `show_overall_discount`, `show_watt`, `warehouse_mode`, `invoice_logo`, `invoice_company_name`, `invoice_tagline`, `invoice_sub_description`, `invoice_contacts_left`, `invoice_contacts_right`, `invoice_primary_color`, `invoice_text_color`, `invoice_terms_notes`, `invoice_branch_1`, `invoice_branch_2`, `invoice_footer_credit`, `invoice_min_rows`, `invoice_show_watermark`, `created_at`, `updated_at`) VALUES
(1, 0, 0, 1, 1, 'product_wise', NULL, 'NTR', 'Trade Mark NO 272076', 'PETAR PARTS', 'FAISAL MEHMOOD\r\n0325 4682466\r\nSOHAIL AKHTAR \r\n03004343754', 'PTCL #\r\n04237122752\r\n04237321331\r\n04237324023', '#c23321', '#000000', '1. No Return no Exchange without bill\r\n2. Change of Mind is not accepted\r\n3. Damaged or Burned not Accepted', NULL, NULL, 'Powered by Prowave Technologies 📞 +92 317 3836 223', 20, 1, '2026-09-28 06:54:22', '2026-10-20 09:00:36');

-- --------------------------------------------------------

--
-- Table structure for table `stocks`
--

CREATE TABLE `stocks` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `qty` int NOT NULL DEFAULT '0',
  `reserved_qty` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `stocks`
--

INSERT INTO `stocks` (`id`, `branch_id`, `product_id`, `qty`, `reserved_qty`, `created_at`, `updated_at`) VALUES
(1, 4, 1, 15, 0, '2026-09-29 04:55:00', '2026-10-21 02:26:21'),
(2, 4, 2, 0, 0, '2026-10-01 18:29:51', '2026-10-01 21:49:23'),
(3, 4, 10, 0, 0, '2026-10-03 07:27:06', '2026-10-03 07:28:16'),
(4, 4, 455, 1995, 0, '2026-10-06 03:55:25', '2026-10-13 06:24:56'),
(5, 4, 454, 30, 0, '2026-10-06 08:24:25', '2026-10-21 02:48:29'),
(6, 4, 472, 986, 0, '2026-10-07 07:38:32', '2026-10-13 02:29:19'),
(7, 4, 456, 1879, 0, '2026-10-07 07:42:30', '2026-10-21 02:48:40'),
(8, 4, 457, 1711, 0, '2026-10-07 07:42:30', '2026-10-14 02:07:31'),
(9, 4, 458, 1312, 0, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(10, 4, 459, 27, 0, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(11, 4, 460, 804, 0, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(12, 4, 461, 87, 0, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(13, 4, 462, 701, 0, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(14, 4, 463, 2, 0, '2026-10-07 07:42:31', '2026-10-07 07:42:31'),
(15, 4, 464, 3698, 0, '2026-10-07 07:42:31', '2026-10-07 07:42:31'),
(16, 4, 465, 2, 0, '2026-10-07 07:42:31', '2026-10-07 07:42:31'),
(17, 4, 466, 91, 0, '2026-10-07 07:42:31', '2026-10-07 07:42:31'),
(18, 4, 645, 0, 0, '2026-10-10 04:31:12', '2026-10-10 04:31:12'),
(19, 4, 655, 0, 0, '2026-10-10 04:48:23', '2026-10-10 04:48:23'),
(20, 4, 662, 0, 0, '2026-10-10 04:59:22', '2026-10-10 04:59:22'),
(21, 4, 707, 0, 0, '2026-10-10 06:00:58', '2026-10-10 06:00:58'),
(22, 4, 746, 0, 0, '2026-10-10 08:20:58', '2026-10-10 08:20:58'),
(23, 4, 545, 0, 0, '2026-10-10 08:23:39', '2026-10-10 08:23:39'),
(24, 4, 756, 0, 0, '2026-10-10 08:38:15', '2026-10-10 08:38:15'),
(25, 4, 801, 0, 0, '2026-10-12 05:27:58', '2026-10-12 05:27:58'),
(26, 4, 805, 0, 0, '2026-10-12 05:31:08', '2026-10-12 05:31:08'),
(27, 4, 819, 0, 0, '2026-10-12 05:51:59', '2026-10-12 05:51:59'),
(28, 4, 829, 0, 0, '2026-10-12 06:03:31', '2026-10-12 06:03:31'),
(29, 4, 847, 0, 0, '2026-10-12 07:08:44', '2026-10-12 07:08:44'),
(30, 4, 843, 0, 0, '2026-10-12 07:09:56', '2026-10-12 07:09:56'),
(31, 4, 860, 0, 0, '2026-10-12 07:21:21', '2026-10-12 07:21:21'),
(32, 4, 865, 0, 0, '2026-10-12 07:24:50', '2026-10-12 07:24:50'),
(33, 4, 894, 0, 0, '2026-10-12 08:43:30', '2026-10-12 08:43:30'),
(34, 4, 1001, 0, 0, '2026-10-13 10:07:24', '2026-10-13 10:07:24'),
(35, 4, 1081, 0, 0, '2026-10-14 07:01:40', '2026-10-14 07:01:40'),
(36, 4, 841, -5, 0, '2026-10-14 10:04:50', '2026-10-21 02:26:21'),
(37, 4, 107, -5, 0, '2026-10-14 10:04:50', '2026-10-21 02:26:21'),
(38, 4, 1073, -5, 0, '2026-10-14 10:04:50', '2026-10-21 02:26:21'),
(39, 4, 6, 0, 0, '2026-10-20 09:04:43', '2026-10-20 09:05:53'),
(40, 4, 3, -10, 0, '2026-10-21 02:29:57', '2026-10-21 02:29:57'),
(41, 4, 84, -100, 0, '2026-10-21 02:29:57', '2026-10-21 02:29:57'),
(42, 4, 797, -200, 0, '2026-10-21 02:29:57', '2026-10-21 02:29:57'),
(43, 4, 4, 0, 0, '2026-10-21 02:51:21', '2026-10-21 02:54:18');

-- --------------------------------------------------------

--
-- Table structure for table `stock_holds`
--

CREATE TABLE `stock_holds` (
  `id` bigint UNSIGNED NOT NULL,
  `sale_id` bigint UNSIGNED NOT NULL,
  `warehouse_order_id` bigint UNSIGNED DEFAULT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `customer_id` bigint UNSIGNED DEFAULT NULL,
  `invoice_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dc_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `available_qty` decimal(15,2) NOT NULL DEFAULT '0.00',
  `deliver_qty` decimal(15,2) NOT NULL DEFAULT '0.00',
  `remaining_qty` decimal(15,2) NOT NULL DEFAULT '0.00',
  `product_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `product_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `unit_price` decimal(15,2) DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `updated_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `stock_movements`
--

CREATE TABLE `stock_movements` (
  `id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `type` enum('in','out','assembly_in','assembly_out','adjustment') COLLATE utf8mb4_unicode_ci NOT NULL,
  `qty` decimal(12,3) NOT NULL,
  `ref_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ref_id` bigint UNSIGNED DEFAULT NULL,
  `ref_uuid` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_auto_pluck` tinyint NOT NULL DEFAULT '0',
  `note` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `stock_movements`
--

INSERT INTO `stock_movements` (`id`, `product_id`, `type`, `qty`, `ref_type`, `ref_id`, `ref_uuid`, `is_auto_pluck`, `note`, `created_at`, `updated_at`, `branch_id`) VALUES
(1, 1, 'out', 1.000, 'SALE', 1, 'BINV-0003', 1, 'Sale Invoice BINV-0003 (Branch Stock)', '2026-09-29 04:55:00', '2026-09-29 04:55:00', NULL),
(2, 1, 'in', 1.000, 'SALE_DELETE', 1, 'INV-0001', 0, 'Sale Deleted - Invoice #INV-0001', '2026-09-29 09:30:42', '2026-09-29 09:30:42', NULL),
(3, 2, 'out', 2.000, 'SALE', 2, 'BINV-0007', 1, 'Sale Invoice BINV-0007 (Branch Stock)', '2026-10-01 18:29:51', '2026-10-01 18:29:51', NULL),
(4, 2, 'in', 2.000, 'SALE_DELETE', 2, 'INV-0002', 0, 'Sale Deleted - Invoice #INV-0002', '2026-10-01 21:49:23', '2026-10-01 21:49:23', NULL),
(5, 1, 'out', 2.000, 'SALE_PARTIAL', 3, 'BINV-0008', 1, 'Partial Sale BINV-0008 (Branch Stock)', '2026-10-03 07:19:20', '2026-10-03 07:19:20', NULL),
(6, 10, 'out', 101.000, 'SALE_PARTIAL', 4, 'BINV-0009', 1, 'Partial Sale BINV-0009 (Branch Stock)', '2026-10-03 07:27:06', '2026-10-03 07:27:06', NULL),
(7, 1, 'in', 10.000, 'SALE_DELETE', 3, 'INV-0003', 0, 'Sale Deleted - Invoice #INV-0003', '2026-10-03 07:28:15', '2026-10-03 07:28:15', NULL),
(8, 10, 'in', 101.000, 'SALE_DELETE', 4, 'INV-0004', 0, 'Sale Deleted - Invoice #INV-0004', '2026-10-03 07:28:16', '2026-10-03 07:28:16', NULL),
(9, 455, 'out', 5.000, 'SALE_PARTIAL', 5, 'BINV-0010', 1, 'Partial Sale BINV-0010 (Warehouse: 4)', '2026-10-06 03:55:25', '2026-10-06 03:55:25', NULL),
(10, 454, 'out', 20.000, 'SALE', 6, 'BINV-0011', 1, 'Sale Invoice BINV-0011 (Branch Stock)', '2026-10-06 08:24:25', '2026-10-06 08:24:25', NULL),
(11, 455, 'out', 10.000, 'SALE', 6, 'BINV-0011', 1, 'Sale Invoice BINV-0011 (Branch Stock)', '2026-10-06 08:24:25', '2026-10-06 08:24:25', NULL),
(12, 454, 'out', 15.000, 'SALE', 6, 'BINV-0011', 1, 'Sale Invoice BINV-0011 (Branch Stock)', '2026-10-06 08:24:25', '2026-10-06 08:24:25', NULL),
(13, 454, 'in', 10000.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-06 08:48:52', '2026-10-06 08:48:52', 4),
(14, 455, 'in', 2000.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-06 08:49:26', '2026-10-06 08:49:26', 4),
(15, 454, 'in', 20.000, 'SALE_DELETE', 6, 'INV-0006', 0, 'Sale Deleted - Invoice #INV-0006', '2026-10-06 08:49:41', '2026-10-06 08:49:41', NULL),
(16, 455, 'in', 10.000, 'SALE_DELETE', 6, 'INV-0006', 0, 'Sale Deleted - Invoice #INV-0006', '2026-10-06 08:49:41', '2026-10-06 08:49:41', NULL),
(17, 454, 'in', 15.000, 'SALE_DELETE', 6, 'INV-0006', 0, 'Sale Deleted - Invoice #INV-0006', '2026-10-06 08:49:41', '2026-10-06 08:49:41', NULL),
(18, 455, 'out', 100.000, 'SALE_PARTIAL', 7, 'BINV-0012', 1, 'Partial Sale BINV-0012 (Warehouse: 7)', '2026-10-06 08:51:15', '2026-10-06 08:51:15', NULL),
(19, 454, 'out', 50.000, 'SALE_PARTIAL', 7, 'BINV-0012', 1, 'Partial Sale BINV-0012 (Warehouse: 7)', '2026-10-06 08:51:15', '2026-10-06 08:51:15', NULL),
(20, 454, 'in', 5.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 06:49:54', '2026-10-07 06:49:54', 4),
(21, 472, 'in', 976.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:38:32', '2026-10-07 07:38:32', 4),
(22, 456, 'in', 1854.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:30', '2026-10-07 07:42:30', 4),
(23, 457, 'in', 1711.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:30', '2026-10-07 07:42:30', 4),
(24, 458, 'in', 1312.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:30', '2026-10-07 07:42:30', 4),
(25, 459, 'in', 27.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:30', '2026-10-07 07:42:30', 4),
(26, 460, 'in', 804.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:30', '2026-10-07 07:42:30', 4),
(27, 461, 'in', 87.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:30', '2026-10-07 07:42:30', 4),
(28, 462, 'in', 701.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:30', '2026-10-07 07:42:30', 4),
(29, 463, 'in', 2.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:30', '2026-10-07 07:42:30', 4),
(30, 464, 'in', 3698.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:31', '2026-10-07 07:42:31', 4),
(31, 465, 'in', 2.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:31', '2026-10-07 07:42:31', 4),
(32, 466, 'in', 91.000, 'OPENING', NULL, NULL, 0, 'Opening stock entry', '2026-10-07 07:42:31', '2026-10-07 07:42:31', 4),
(33, 454, 'out', 9985.000, 'OPENING_ADJ', NULL, NULL, 0, 'Opening stock adjustment (edit)', '2026-10-07 08:00:23', '2026-10-07 08:00:23', 4),
(34, 1, 'out', 11.000, 'OPENING_ADJ', NULL, NULL, 0, 'Opening stock adjustment (edit)', '2026-10-07 08:15:06', '2026-10-07 08:15:06', 4),
(35, 472, 'out', 25.000, 'SALE', 8, 'BINV-0013', 1, 'Sale Invoice BINV-0013 (Warehouse: 7)', '2026-10-07 08:35:54', '2026-10-07 08:35:54', NULL),
(36, 472, 'out', 15.000, 'SALE_PARTIAL', 9, 'BINV-0014', 1, 'Partial Sale BINV-0014 (Branch Stock)', '2026-10-07 08:37:26', '2026-10-07 08:37:26', NULL),
(37, 456, 'out', 25.000, 'SALE_PARTIAL', 10, 'BINV-0016', 1, 'Partial Sale BINV-0016 (Branch Stock)', '2026-10-07 08:49:44', '2026-10-07 08:49:44', NULL),
(38, 456, 'in', 50.000, 'SALE_DELETE', 10, 'INV-0010', 0, 'Sale Deleted - Invoice #INV-0010', '2026-10-07 08:53:45', '2026-10-07 08:53:45', NULL),
(39, 472, 'in', 25.000, 'SALE_DELETE', 9, 'INV-0009', 0, 'Sale Deleted - Invoice #INV-0009', '2026-10-07 08:53:56', '2026-10-07 08:53:56', NULL),
(40, 1, 'out', 2.000, 'SALE_PARTIAL', 11, 'BINV-0017', 1, 'Partial Sale BINV-0017 (Branch Stock)', '2026-10-07 09:25:20', '2026-10-07 09:25:20', NULL),
(41, 1, 'in', 17.000, 'OPENING_ADJ', NULL, NULL, 0, 'Opening stock adjustment (edit)', '2026-10-07 09:31:22', '2026-10-07 09:31:22', 4),
(42, 455, 'in', 5.000, 'SALE_DELETE', 5, 'INV-0005', 0, 'Sale Deleted - Invoice #INV-0005', '2026-10-07 09:35:08', '2026-10-07 09:35:08', NULL),
(43, 1, 'out', 10.000, 'PARTIAL_DELIVERY', 12, 'BINV-0017', 1, 'Partial Delivery INV-0012 from Booking BINV-0017', '2026-10-07 09:50:50', '2026-10-07 09:50:50', NULL),
(44, 456, 'out', 30.000, 'PARTIAL_DELIVERY', 13, 'BINV-0016', 1, 'Partial Delivery INV-0013 from Booking BINV-0016', '2026-10-07 09:52:25', '2026-10-07 09:52:25', NULL),
(45, 472, 'out', 15.000, 'PARTIAL_DELIVERY', 14, 'BINV-0014', 1, 'Partial Delivery INV-0014 from Booking BINV-0014', '2026-10-07 09:53:29', '2026-10-07 09:53:29', NULL),
(46, 456, 'out', 10.000, 'PARTIAL_DELIVERY', 15, 'BINV-0016', 1, 'Partial Delivery INV-0015 from Booking BINV-0016', '2026-10-07 09:55:35', '2026-10-07 09:55:35', NULL),
(47, 456, 'in', 10.000, 'SALE_DELETE', 15, 'INV-0015', 0, 'Sale Deleted - Invoice #INV-0015', '2026-10-09 03:07:54', '2026-10-09 03:07:54', NULL),
(48, 472, 'out', 15.000, 'SALE', 16, 'BINV-0018', 1, 'Sale Invoice BINV-0018 (Warehouse: 7)', '2026-10-09 03:08:54', '2026-10-09 03:08:54', NULL),
(49, 472, 'in', 15.000, 'SALE_DELETE', 16, 'INV-0016', 0, 'Sale Deleted - Invoice #INV-0016', '2026-10-09 03:09:24', '2026-10-09 03:09:24', NULL),
(50, 472, 'in', 15.000, 'SALE_DELETE', 14, 'INV-0014', 0, 'Sale Deleted - Invoice #INV-0014', '2026-10-09 03:09:31', '2026-10-09 03:09:31', NULL),
(51, 456, 'in', 30.000, 'SALE_DELETE', 13, 'INV-0013', 0, 'Sale Deleted - Invoice #INV-0013', '2026-10-09 04:07:43', '2026-10-09 04:07:43', NULL),
(52, 1, 'in', 10.000, 'SALE_DELETE', 12, 'INV-0012', 0, 'Sale Deleted - Invoice #INV-0012', '2026-10-09 04:07:51', '2026-10-09 04:07:51', NULL),
(53, 1, 'in', 10.000, 'SALE_DELETE', 11, 'INV-0011', 0, 'Sale Deleted - Invoice #INV-0011', '2026-10-09 04:07:57', '2026-10-09 04:07:57', NULL),
(54, 472, 'in', 25.000, 'SALE_DELETE', 8, 'INV-0008', 0, 'Sale Deleted - Invoice #INV-0008', '2026-10-09 04:08:10', '2026-10-09 04:08:10', NULL),
(59, 455, 'in', 100.000, 'SALE_DELETE', 7, 'INV-0007', 0, 'Sale Deleted - Invoice #INV-0007', '2026-10-13 02:08:03', '2026-10-13 02:08:03', NULL),
(60, 454, 'in', 50.000, 'SALE_DELETE', 7, 'INV-0007', 0, 'Sale Deleted - Invoice #INV-0007', '2026-10-13 02:08:03', '2026-10-13 02:08:03', NULL),
(61, 472, 'out', 50.000, 'SALE', 17, 'BINV-0020', 1, 'Sale Invoice BINV-0020 (Warehouse: 7)', '2026-10-13 02:25:16', '2026-10-13 02:25:16', NULL),
(62, 472, 'in', 50.000, 'SALE_DELETE', 17, 'INV-0017', 0, 'Sale Deleted - Invoice #INV-0017', '2026-10-13 02:29:19', '2026-10-13 02:29:19', NULL),
(63, 455, 'out', 50.000, 'SALE', 18, 'BINV-0021', 1, 'Sale Invoice BINV-0021 (Warehouse: 7)', '2026-10-13 06:22:40', '2026-10-13 06:22:40', NULL),
(64, 455, 'in', 50.000, 'SALE_DELETE', 18, 'INV-0018', 0, 'Sale Deleted - Invoice #INV-0018', '2026-10-13 06:24:56', '2026-10-13 06:24:56', NULL),
(65, 457, 'out', 10.000, 'SALE', 19, 'BINV-0022', 1, 'Sale Invoice BINV-0022 (Warehouse: 7)', '2026-10-14 02:02:55', '2026-10-14 02:02:55', NULL),
(66, 457, 'in', 10.000, 'SALE_DELETE', 19, 'INV-0019', 0, 'Sale Deleted - Invoice #INV-0019', '2026-10-14 02:07:31', '2026-10-14 02:07:31', NULL),
(67, 841, 'out', 5.000, 'SALE', 20, 'INV-0020', 1, 'Sale Invoice INV-0020 (Branch Stock)', '2026-10-14 10:04:50', '2026-10-14 10:04:50', NULL),
(68, 1, 'out', 5.000, 'SALE', 20, 'INV-0020', 1, 'Sale Invoice INV-0020 (Branch Stock)', '2026-10-14 10:04:50', '2026-10-14 10:04:50', NULL),
(69, 107, 'out', 5.000, 'SALE', 20, 'INV-0020', 1, 'Sale Invoice INV-0020 (Branch Stock)', '2026-10-14 10:04:50', '2026-10-14 10:04:50', NULL),
(70, 1073, 'out', 5.000, 'SALE', 20, 'INV-0020', 1, 'Sale Invoice INV-0020 (Branch Stock)', '2026-10-14 10:04:50', '2026-10-14 10:04:50', NULL),
(71, 456, 'out', 12.000, 'SALE', 21, 'INV-0021', 1, 'Sale Invoice INV-0021 (Warehouse: 7)', '2026-10-20 02:18:28', '2026-10-20 02:18:28', 4),
(72, 454, 'out', 20.000, 'SALE_PARTIAL', 22, 'BINV-0023', 1, 'Partial Sale BINV-0023 (Branch Stock)', '2026-10-20 02:21:32', '2026-10-20 02:21:32', 4),
(73, 6, 'out', 5.000, 'SALE', 23, 'BINV-0024', 1, 'Sale Invoice INV-0023 (Warehouse: 2)', '2026-10-20 09:04:43', '2026-10-20 09:04:43', 4),
(74, 6, 'in', 5.000, 'SALE_DELETE', 23, 'INV-0023', 0, 'Sale Deleted - Invoice #INV-0023', '2026-10-20 09:05:53', '2026-10-20 09:05:53', 4),
(75, 3, 'out', 10.000, 'SALE', 24, 'INV-0024', 1, 'Sale Invoice INV-0024 (Warehouse: 2)', '2026-10-21 02:29:57', '2026-10-21 02:29:57', 4),
(76, 84, 'out', 100.000, 'SALE', 24, 'INV-0024', 1, 'Sale Invoice INV-0024 (Warehouse: 2)', '2026-10-21 02:29:57', '2026-10-21 02:29:57', 4),
(77, 797, 'out', 200.000, 'SALE', 24, 'INV-0024', 1, 'Sale Invoice INV-0024 (Warehouse: 2)', '2026-10-21 02:29:57', '2026-10-21 02:29:57', 4),
(78, 454, 'in', 50.000, 'SALE_DELETE', 22, 'INV-0022', 0, 'Sale Deleted - Invoice #INV-0022', '2026-10-21 02:48:29', '2026-10-21 02:48:29', 4),
(79, 456, 'in', 12.000, 'SALE_DELETE', 21, 'INV-0021', 0, 'Sale Deleted - Invoice #INV-0021', '2026-10-21 02:48:40', '2026-10-21 02:48:40', 4),
(80, 4, 'out', 10.000, 'SALE', 25, 'INV-0025', 1, 'Sale Invoice INV-0025 (Warehouse: 2)', '2026-10-21 02:51:21', '2026-10-21 02:51:21', 4),
(81, 4, 'in', 10.000, 'SALE_DELETE', 25, 'INV-0025', 0, 'Sale Deleted - Invoice #INV-0025', '2026-10-21 02:54:18', '2026-10-21 02:54:18', 4);

-- --------------------------------------------------------

--
-- Table structure for table `stock_requests`
--

CREATE TABLE `stock_requests` (
  `id` bigint UNSIGNED NOT NULL,
  `from_branch_id` bigint UNSIGNED NOT NULL,
  `to_branch_id` bigint UNSIGNED NOT NULL,
  `status` enum('pending','approved','rejected') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `approved_by` bigint UNSIGNED DEFAULT NULL,
  `approved_at` timestamp NULL DEFAULT NULL,
  `rejection_reason` text COLLATE utf8mb4_unicode_ci,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `stock_request_items`
--

CREATE TABLE `stock_request_items` (
  `id` bigint UNSIGNED NOT NULL,
  `stock_request_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `requested_qty` int NOT NULL DEFAULT '0',
  `approved_qty` int DEFAULT NULL COMMENT 'Approved quantity (can be less than requested)',
  `from_warehouse_id` bigint UNSIGNED DEFAULT NULL COMMENT 'Warehouse selected during approval',
  `to_warehouse_id` bigint UNSIGNED DEFAULT NULL COMMENT 'Destination warehouse ID',
  `unit_price` decimal(10,2) DEFAULT NULL COMMENT 'Price at time of approval',
  `delivery_charges` decimal(12,2) DEFAULT NULL COMMENT 'Delivery charges for this item',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `stock_transfers`
--

CREATE TABLE `stock_transfers` (
  `id` bigint UNSIGNED NOT NULL,
  `from_warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `to_warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `to_shop` tinyint(1) NOT NULL DEFAULT '0',
  `product_id` bigint UNSIGNED NOT NULL,
  `quantity` int NOT NULL DEFAULT '0',
  `status` enum('pending','approved','completed','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'completed',
  `stock_request_id` bigint UNSIGNED DEFAULT NULL,
  `approved_by` bigint UNSIGNED DEFAULT NULL,
  `approved_at` timestamp NULL DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `from_branch_id` bigint UNSIGNED DEFAULT NULL,
  `to_branch_id` bigint UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `subcategories`
--

CREATE TABLE `subcategories` (
  `id` bigint UNSIGNED NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `subcategories`
--

INSERT INTO `subcategories` (`id`, `name`, `category_id`, `created_at`, `updated_at`) VALUES
(1, 'AIR CLEANER FILTER LR4105 LOCAL', 1, '2026-09-28 09:29:11', '2026-09-28 09:29:11'),
(2, 'AIR CLEANER FILTER LR4105', 1, '2026-09-28 09:30:32', '2026-09-28 09:30:32'),
(3, 'PETER PARTS', 1, '2026-09-29 02:15:26', '2026-09-29 02:15:26'),
(4, 'SOLAR PANEL', 1, '2026-10-05 09:30:50', '2026-10-05 09:30:50');

-- --------------------------------------------------------

--
-- Table structure for table `transports`
--

CREATE TABLE `transports` (
  `id` bigint UNSIGNED NOT NULL,
  `admin_or_user_id` bigint UNSIGNED DEFAULT NULL,
  `company_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_ur` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mobile` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` text COLLATE utf8mb4_unicode_ci,
  `address_ur` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `units`
--

CREATE TABLE `units` (
  `id` bigint UNSIGNED NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `units`
--

INSERT INTO `units` (`id`, `name`, `created_at`, `updated_at`) VALUES
(1, 'PCS', '2026-09-28 07:28:49', '2026-09-28 07:28:49'),
(2, 'SET', '2026-09-28 07:29:04', '2026-09-28 07:29:04');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `usertype` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'admin',
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `branch_id`, `name`, `email`, `email_verified_at`, `usertype`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, NULL, 'admin', 'admin@admin.com', NULL, 'admin', '$2y$10$GmbE3yUoGDy7sSAnzodd2uMwGUm9nc61CNixAdKCD97XV4my1S2My', 'QK7zZctebZ3a7EhwX4tHWhYZ7FKQEqzfuNQQwxudKJXETcwJLzSLAiO9UzI1', '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(2, NULL, 'faraz memon', 'f@gmail.com', NULL, 'admin', '$2y$10$3VdJd6okNaTJOCrqz72VB.Klz/xYddiA0meVuW3t.hBzIOJnjwzQS', NULL, '2026-09-28 06:43:42', '2026-09-28 06:43:42'),
(6, NULL, 'waqas', 'waqas@admin.com', NULL, 'admin', '$2y$10$EAlbCLMgIkCCNe6.M0FsX.c2wSIzBJTJoT8xWbc2/wjc5C.ENbBEW', NULL, '2026-09-28 07:27:52', '2026-09-28 07:27:52'),
(7, 4, 'waqar', 'waqar@admin.com', NULL, 'admin', '$2y$10$yhDl/CmRUv2ZIe/ifGhpBOWVlvlE6LkHiv/ubZRviSd7qMoR2kuFC', NULL, '2026-09-28 07:35:06', '2026-09-28 07:35:06'),
(8, NULL, 'Burhan', 'burhan@admin.com', NULL, 'admin', '$2y$10$l5tTDgwvAaOL0cvIIeLRX.hUpHb6Y/N05O9.WHDrd4Tw1C3VbPgwm', 'opmWmfjWRqlVsiXWJeu7nvTKEVrowCjB10pDBqr1BJm4r2vJ6ectmZBeCQhc', '2026-09-28 08:00:10', '2026-09-28 08:00:10'),
(9, 4, 'burhan', 'burhan@gmail.com', NULL, 'admin', '$2y$10$WKyns4Nb2k/LxOiaUdtNUezEK2PQk6XI3dEsstriSYCFrDgR1yQju', NULL, '2026-09-28 08:02:36', '2026-09-28 08:02:36'),
(10, 4, 'Ashfaq', 'ashfaq@admin.com', NULL, 'admin', '$2y$10$S9CRaCSxPZ3x3odSPO4yMe8c6f0nmIbvtmKwHz.CRVuuVk8BPSWBW', NULL, '2026-09-28 08:04:40', '2026-09-28 08:04:40'),
(11, NULL, 'Faisal', 'faisal@admin.com', NULL, 'admin', '$2y$10$1ui3K1.s5TI/neMJ3ake1ezw8Ttn2KE48WJmACFRdhBOBlb1QcVoS', NULL, '2026-09-28 08:05:58', '2026-09-28 08:05:58'),
(12, 4, 'Faisal', 'faisal@gmail.com', NULL, 'admin', '$2y$10$.xsrylO6ZrMHiBQf7deZxOsUeLExb6I8HodjLMwG.6SkLEnsw1kHC', NULL, '2026-09-28 08:06:37', '2026-09-28 08:06:37'),
(13, 4, 'Sohail', 'sohail@admin.com', NULL, 'admin', '$2y$10$C3DKh7yTHpcgbs37Zov8Ue/dwi.onye7ftVbpOvSUAdJGTfTmIZl6', NULL, '2026-09-28 08:07:31', '2026-09-28 08:07:31'),
(15, NULL, 'Test', 'test@gmail.com', NULL, 'admin', '$2y$10$aSu6AvVx0NO5kn87z389OeTtBpLqLAj7l5MY5tqJPEjD.AFfOTVxS', NULL, '2026-10-13 05:07:24', '2026-10-13 05:07:24');

-- --------------------------------------------------------

--
-- Table structure for table `user_warehouses`
--

CREATE TABLE `user_warehouses` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `warehouse_id` bigint UNSIGNED NOT NULL,
  `is_incharge` tinyint(1) NOT NULL DEFAULT '0',
  `notes` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_warehouses`
--

INSERT INTO `user_warehouses` (`id`, `user_id`, `branch_id`, `warehouse_id`, `is_incharge`, `notes`, `created_at`, `updated_at`) VALUES
(1, 7, 4, 1, 1, NULL, '2026-10-01 21:44:01', '2026-10-01 21:44:01'),
(2, 7, 4, 2, 1, NULL, '2026-10-01 21:44:01', '2026-10-01 21:44:01'),
(3, 7, 4, 3, 1, NULL, '2026-10-01 21:44:01', '2026-10-01 21:44:01'),
(4, 7, 4, 4, 1, NULL, '2026-10-01 21:44:01', '2026-10-01 21:44:01'),
(5, 7, 4, 5, 1, NULL, '2026-10-01 21:44:01', '2026-10-01 21:44:01'),
(6, 7, 4, 6, 1, NULL, '2026-10-01 21:44:01', '2026-10-01 21:44:01'),
(7, 9, 4, 1, 1, NULL, '2026-10-01 21:44:23', '2026-10-01 21:44:23'),
(8, 9, 4, 2, 1, NULL, '2026-10-01 21:44:23', '2026-10-01 21:44:23'),
(9, 9, 4, 3, 1, NULL, '2026-10-01 21:44:23', '2026-10-01 21:44:23'),
(10, 9, 4, 4, 1, NULL, '2026-10-01 21:44:23', '2026-10-01 21:44:23'),
(11, 9, 4, 5, 1, NULL, '2026-10-01 21:44:23', '2026-10-01 21:44:23'),
(12, 9, 4, 6, 1, NULL, '2026-10-01 21:44:23', '2026-10-01 21:44:23'),
(13, 10, 4, 1, 1, NULL, '2026-10-01 21:44:41', '2026-10-01 21:44:41'),
(14, 10, 4, 2, 1, NULL, '2026-10-01 21:44:41', '2026-10-01 21:44:41'),
(15, 10, 4, 3, 1, NULL, '2026-10-01 21:44:41', '2026-10-01 21:44:41'),
(16, 10, 4, 4, 1, NULL, '2026-10-01 21:44:41', '2026-10-01 21:44:41'),
(17, 10, 4, 5, 1, NULL, '2026-10-01 21:44:41', '2026-10-01 21:44:41'),
(18, 10, 4, 6, 1, NULL, '2026-10-01 21:44:41', '2026-10-01 21:44:41'),
(19, 12, 4, 1, 1, NULL, '2026-10-01 21:45:14', '2026-10-01 21:45:14'),
(20, 12, 4, 2, 1, NULL, '2026-10-01 21:45:14', '2026-10-01 21:45:14'),
(21, 12, 4, 3, 1, NULL, '2026-10-01 21:45:14', '2026-10-01 21:45:14'),
(22, 12, 4, 4, 1, NULL, '2026-10-01 21:45:14', '2026-10-01 21:45:14'),
(23, 12, 4, 5, 1, NULL, '2026-10-01 21:45:14', '2026-10-01 21:45:14'),
(24, 12, 4, 6, 1, NULL, '2026-10-01 21:45:14', '2026-10-01 21:45:14');

-- --------------------------------------------------------

--
-- Table structure for table `vendors`
--

CREATE TABLE `vendors` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL DEFAULT '0',
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `company_names` text COLLATE utf8mb4_unicode_ci,
  `brand_ids` text COLLATE utf8mb4_unicode_ci,
  `opening_balance` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vendor_bilties`
--

CREATE TABLE `vendor_bilties` (
  `id` bigint UNSIGNED NOT NULL,
  `vendor_id` bigint UNSIGNED NOT NULL,
  `purchase_id` bigint UNSIGNED DEFAULT NULL,
  `bilty_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `transporter_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `delivery_date` date DEFAULT NULL,
  `note` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vendor_ledgers`
--

CREATE TABLE `vendor_ledgers` (
  `id` bigint UNSIGNED NOT NULL,
  `admin_or_user_id` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `vendor_id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `opening_balance` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `previous_balance` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `closing_balance` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `transaction_type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'purchase, payment, credit_note, adjustment',
  `reference_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Purchase ID, Payment Voucher ID, etc.',
  `transaction_date` date DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `debit_amount` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'Payment reduces payable',
  `credit_amount` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'Purchase increases payable',
  `running_balance` decimal(12,2) DEFAULT NULL COMMENT 'Cumulative balance after this transaction'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vendor_payments`
--

CREATE TABLE `vendor_payments` (
  `id` bigint UNSIGNED NOT NULL,
  `vendor_id` bigint UNSIGNED NOT NULL,
  `admin_or_user_id` bigint UNSIGNED NOT NULL,
  `payment_date` date DEFAULT NULL,
  `amount` decimal(12,2) DEFAULT NULL,
  `payment_method` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `note` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vendor_remaining`
--

CREATE TABLE `vendor_remaining` (
  `id` bigint UNSIGNED NOT NULL,
  `purchase_id` bigint UNSIGNED NOT NULL,
  `vendor_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `ordered_qty` int NOT NULL DEFAULT '0',
  `received_qty` int NOT NULL DEFAULT '0',
  `remaining_qty` int NOT NULL DEFAULT '0',
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vouchers`
--

CREATE TABLE `vouchers` (
  `id` bigint UNSIGNED NOT NULL,
  `voucher_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sales_officer` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `date` date NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `person` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sub_head` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `narration` text COLLATE utf8mb4_unicode_ci,
  `amount` decimal(15,2) NOT NULL,
  `from_branch_id` bigint UNSIGNED DEFAULT NULL,
  `to_branch_id` bigint UNSIGNED DEFAULT NULL,
  `from_account_id` bigint UNSIGNED DEFAULT NULL,
  `to_account_id` bigint UNSIGNED DEFAULT NULL,
  `method` enum('cash','bank','cheque') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'cash',
  `reference` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `status` enum('draft','posted') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_stock_onhand`
-- (See below for the actual view)
--
CREATE TABLE `v_stock_onhand` (
`product_id` bigint unsigned
,`onhand_qty` decimal(34,3)
);

-- --------------------------------------------------------

--
-- Table structure for table `warehouses`
--

CREATE TABLE `warehouses` (
  `id` bigint UNSIGNED NOT NULL,
  `warehouse_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `creater_id` bigint UNSIGNED DEFAULT NULL,
  `location` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `warehouses`
--

INSERT INTO `warehouses` (`id`, `warehouse_name`, `creater_id`, `location`, `remarks`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'SHOP', 1, 'BABAR STREET', NULL, '2026-09-28 07:31:35', '2026-09-28 07:31:35', NULL),
(2, 'ALK-G#1', 1, 'BABAR STREET', NULL, '2026-09-28 07:32:54', '2026-09-28 07:32:54', NULL),
(3, 'ALK-G#2', 1, 'DIL M ROAD', NULL, '2026-09-28 07:33:56', '2026-09-28 07:33:56', NULL),
(4, 'ALK-G#3', 1, 'DIL M ROAD', NULL, '2026-09-28 07:34:27', '2026-09-28 07:34:27', NULL),
(5, 'ALK-G#4', 1, 'DIL M ROAD', NULL, '2026-09-28 07:34:46', '2026-09-28 07:34:46', NULL),
(6, 'ALK-G#5', 1, 'DIL M ROAD', NULL, '2026-09-28 07:35:12', '2026-09-28 07:35:12', NULL),
(7, 'GAJUMATTA WAREHOUSE', 9, 'GAJUMATA', NULL, '2026-10-06 08:41:10', '2026-10-07 05:35:23', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `warehouse_orders`
--

CREATE TABLE `warehouse_orders` (
  `id` bigint UNSIGNED NOT NULL,
  `dc_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `delivery_location_type` enum('warehouse','branch') COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Type of delivery location',
  `branch_id` bigint UNSIGNED DEFAULT NULL,
  `customer_id` bigint UNSIGNED DEFAULT NULL,
  `sale_id` bigint UNSIGNED DEFAULT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `items` json DEFAULT NULL,
  `delivered_qty` decimal(10,2) DEFAULT '0.00' COMMENT 'Total quantity delivered via gatepasses',
  `remaining_qty` decimal(10,2) DEFAULT '0.00' COMMENT 'Quantity still pending delivery',
  `prepared_by` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `updated_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `warehouse_orders`
--

INSERT INTO `warehouse_orders` (`id`, `dc_no`, `warehouse_id`, `delivery_location_type`, `branch_id`, `customer_id`, `sale_id`, `status`, `remarks`, `items`, `delivered_qty`, `remaining_qty`, `prepared_by`, `created_by`, `updated_by`, `created_at`, `updated_at`) VALUES
(4, 'INV-0005-WH4', 4, NULL, NULL, NULL, NULL, 'pending', NULL, NULL, 0.00, 0.00, 'burhan', 9, 9, '2026-10-06 03:57:09', '2026-10-06 03:57:09');

-- --------------------------------------------------------

--
-- Table structure for table `warehouse_order_items`
--

CREATE TABLE `warehouse_order_items` (
  `id` bigint UNSIGNED NOT NULL,
  `warehouse_order_id` bigint UNSIGNED NOT NULL,
  `sale_item_id` bigint UNSIGNED DEFAULT NULL,
  `product_id` bigint UNSIGNED DEFAULT NULL,
  `product_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `item_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `qty` decimal(14,4) NOT NULL DEFAULT '0.0000',
  `retail_price` decimal(14,2) DEFAULT NULL,
  `amount` decimal(14,2) DEFAULT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `warehouse_stocks`
--

CREATE TABLE `warehouse_stocks` (
  `id` bigint UNSIGNED NOT NULL,
  `branch_id` bigint UNSIGNED NOT NULL,
  `warehouse_id` bigint UNSIGNED DEFAULT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `quantity` int NOT NULL DEFAULT '0',
  `price` decimal(12,2) DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `warehouse_stocks`
--

INSERT INTO `warehouse_stocks` (`id`, `branch_id`, `warehouse_id`, `product_id`, `quantity`, `price`, `remarks`, `created_at`, `updated_at`) VALUES
(2, 4, NULL, 2, -2, NULL, NULL, '2026-10-01 18:29:51', '2026-10-01 18:29:51'),
(3, 4, NULL, 10, -101, NULL, NULL, '2026-10-03 07:27:06', '2026-10-03 07:27:06'),
(4, 4, 4, 455, -5, NULL, NULL, '2026-10-06 03:55:25', '2026-10-07 09:35:08'),
(6, 4, NULL, 455, -10, NULL, NULL, '2026-10-06 08:24:25', '2026-10-06 08:24:25'),
(8, 4, 7, 455, 2000, 0.00, NULL, '2026-10-06 08:49:26', '2026-10-13 06:24:56'),
(9, 4, 7, 472, 976, 0.00, NULL, '2026-10-07 07:38:32', '2026-10-13 02:29:19'),
(10, 4, 7, 456, 1854, 0.00, NULL, '2026-10-07 07:42:30', '2026-10-21 02:48:40'),
(11, 4, 7, 457, 1711, 0.00, NULL, '2026-10-07 07:42:30', '2026-10-14 02:07:31'),
(12, 4, 7, 458, 1312, 0.00, NULL, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(13, 4, 7, 459, 27, 0.00, NULL, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(14, 4, 7, 460, 804, 0.00, NULL, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(15, 4, 7, 461, 87, 0.00, NULL, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(16, 4, 7, 462, 701, 0.00, NULL, '2026-10-07 07:42:30', '2026-10-07 07:42:30'),
(17, 4, 7, 463, 2, 0.00, NULL, '2026-10-07 07:42:31', '2026-10-07 07:42:31'),
(18, 4, 7, 464, 3698, 0.00, NULL, '2026-10-07 07:42:31', '2026-10-07 07:42:31'),
(19, 4, 7, 465, 2, 0.00, NULL, '2026-10-07 07:42:31', '2026-10-07 07:42:31'),
(20, 4, 7, 466, 91, 0.00, NULL, '2026-10-07 07:42:31', '2026-10-07 07:42:31'),
(22, 4, NULL, 454, -20, 0.00, NULL, '2026-10-07 08:00:24', '2026-10-21 02:48:29'),
(24, 4, NULL, 489, 0, 0.00, NULL, '2026-10-07 08:19:44', '2026-10-07 08:19:44'),
(26, 4, NULL, 472, -15, NULL, NULL, '2026-10-07 08:37:26', '2026-10-07 08:37:26'),
(27, 4, NULL, 456, -25, NULL, NULL, '2026-10-07 08:49:44', '2026-10-07 08:49:44'),
(28, 4, NULL, 527, 0, 0.00, NULL, '2026-10-07 08:57:35', '2026-10-07 08:57:35'),
(30, 4, NULL, 1, 0, 0.00, NULL, '2026-10-07 09:31:22', '2026-10-20 02:13:02'),
(34, 4, NULL, 645, 0, 0.00, NULL, '2026-10-10 04:31:12', '2026-10-10 04:31:12'),
(35, 4, NULL, 655, 0, 0.00, NULL, '2026-10-10 04:48:23', '2026-10-10 04:48:23'),
(36, 4, NULL, 662, 0, 0.00, NULL, '2026-10-10 04:59:22', '2026-10-10 04:59:22'),
(37, 4, NULL, 707, 0, 0.00, NULL, '2026-10-10 06:00:58', '2026-10-10 06:00:58'),
(38, 4, NULL, 746, 0, 0.00, NULL, '2026-10-10 08:20:58', '2026-10-10 08:20:58'),
(39, 4, NULL, 545, 0, 0.00, NULL, '2026-10-10 08:23:39', '2026-10-10 08:23:39'),
(40, 4, NULL, 756, 0, 0.00, NULL, '2026-10-10 08:38:15', '2026-10-10 08:38:15'),
(42, 4, NULL, 801, 0, 0.00, NULL, '2026-10-12 05:27:58', '2026-10-12 05:27:58'),
(43, 4, NULL, 805, 0, 0.00, NULL, '2026-10-12 05:31:08', '2026-10-12 05:31:08'),
(44, 4, NULL, 819, 0, 0.00, NULL, '2026-10-12 05:51:59', '2026-10-12 05:51:59'),
(45, 4, NULL, 829, 0, 0.00, NULL, '2026-10-12 06:03:31', '2026-10-12 06:03:31'),
(46, 4, NULL, 847, 0, 0.00, NULL, '2026-10-12 07:08:44', '2026-10-12 07:08:44'),
(47, 4, NULL, 843, 0, 0.00, NULL, '2026-10-12 07:09:56', '2026-10-12 07:09:56'),
(48, 4, NULL, 860, 0, 0.00, NULL, '2026-10-12 07:21:21', '2026-10-12 07:21:21'),
(49, 4, NULL, 865, 0, 0.00, NULL, '2026-10-12 07:24:50', '2026-10-12 07:24:50'),
(50, 4, NULL, 894, 0, 0.00, NULL, '2026-10-12 08:43:30', '2026-10-12 08:43:30'),
(51, 4, 7, 454, 50, NULL, NULL, '2026-10-13 02:08:03', '2026-10-13 02:08:03'),
(52, 4, NULL, 1001, 0, 0.00, NULL, '2026-10-13 10:07:24', '2026-10-13 10:07:24'),
(53, 4, NULL, 1081, 0, 0.00, NULL, '2026-10-14 07:01:40', '2026-10-14 07:01:40'),
(54, 4, NULL, 841, 0, NULL, NULL, '2026-10-14 10:04:50', '2026-10-20 02:13:02'),
(55, 4, NULL, 107, 0, NULL, NULL, '2026-10-14 10:04:50', '2026-10-20 02:13:02'),
(56, 4, NULL, 1073, 0, NULL, NULL, '2026-10-14 10:04:50', '2026-10-20 02:13:02'),
(57, 4, 2, 841, -5, NULL, NULL, '2026-10-20 02:13:02', '2026-10-21 02:26:21'),
(58, 4, 2, 1, -5, NULL, NULL, '2026-10-20 02:13:02', '2026-10-21 02:26:21'),
(59, 4, 2, 107, -5, NULL, NULL, '2026-10-20 02:13:02', '2026-10-21 02:26:21'),
(60, 4, 2, 1073, -5, NULL, NULL, '2026-10-20 02:13:02', '2026-10-21 02:26:21'),
(61, 4, 2, 6, 0, NULL, NULL, '2026-10-20 09:04:43', '2026-10-20 09:05:53'),
(62, 4, 2, 3, -10, NULL, NULL, '2026-10-21 02:29:57', '2026-10-21 02:29:57'),
(63, 4, 2, 84, -100, NULL, NULL, '2026-10-21 02:29:57', '2026-10-21 02:29:57'),
(64, 4, 2, 797, -200, NULL, NULL, '2026-10-21 02:29:57', '2026-10-21 02:29:57'),
(65, 4, 2, 4, 0, NULL, NULL, '2026-10-21 02:51:21', '2026-10-21 02:54:18');

-- --------------------------------------------------------

--
-- Table structure for table `zones`
--

CREATE TABLE `zones` (
  `id` bigint UNSIGNED NOT NULL,
  `zone` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `accounts`
--
ALTER TABLE `accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `accounts_branch_account_code_unique` (`branch_id`,`account_code`),
  ADD KEY `accounts_head_id_foreign` (`head_id`);

--
-- Indexes for table `account_edit_histories`
--
ALTER TABLE `account_edit_histories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `account_edit_histories_account_id_foreign` (`account_id`),
  ADD KEY `account_edit_histories_user_id_foreign` (`user_id`);

--
-- Indexes for table `account_heads`
--
ALTER TABLE `account_heads`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `account_heads_name_unique` (`name`);

--
-- Indexes for table `account_ledger_entries`
--
ALTER TABLE `account_ledger_entries`
  ADD PRIMARY KEY (`id`),
  ADD KEY `account_ledger_entries_branch_id_foreign` (`branch_id`),
  ADD KEY `account_ledger_entries_account_id_transaction_date_index` (`account_id`,`transaction_date`),
  ADD KEY `account_ledger_entries_account_id_voucher_type_index` (`account_id`,`voucher_type`);

--
-- Indexes for table `branches`
--
ALTER TABLE `branches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `branch_accounts`
--
ALTER TABLE `branch_accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `branch_accounts_branch_id_unique` (`branch_id`);

--
-- Indexes for table `branch_product_codes`
--
ALTER TABLE `branch_product_codes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `branch_product_codes_branch_id_product_id_unique` (`branch_id`,`product_id`),
  ADD KEY `branch_product_codes_product_id_foreign` (`product_id`);

--
-- Indexes for table `branch_transactions`
--
ALTER TABLE `branch_transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `branch_transactions_created_by_foreign` (`created_by`),
  ADD KEY `branch_transactions_branch_id_created_at_index` (`branch_id`,`created_at`),
  ADD KEY `branch_transactions_related_branch_id_created_at_index` (`related_branch_id`,`created_at`),
  ADD KEY `branch_transactions_reference_type_index` (`reference_type`);

--
-- Indexes for table `branch_warehouse`
--
ALTER TABLE `branch_warehouse`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `branch_warehouse_branch_id_warehouse_id_unique` (`branch_id`,`warehouse_id`),
  ADD KEY `branch_warehouse_warehouse_id_foreign` (`warehouse_id`);

--
-- Indexes for table `brands`
--
ALTER TABLE `brands`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `chart_of_accounts`
--
ALTER TABLE `chart_of_accounts`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `complaints`
--
ALTER TABLE `complaints`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `complaints_complaint_no_unique` (`complaint_no`),
  ADD KEY `complaints_branch_id_foreign` (`branch_id`),
  ADD KEY `complaints_customer_id_foreign` (`customer_id`),
  ADD KEY `complaints_product_id_foreign` (`product_id`),
  ADD KEY `complaints_resolved_by_foreign` (`resolved_by`),
  ADD KEY `complaints_created_by_foreign` (`created_by`);

--
-- Indexes for table `complaint_home_services`
--
ALTER TABLE `complaint_home_services`
  ADD PRIMARY KEY (`id`),
  ADD KEY `complaint_home_services_complaint_id_foreign` (`complaint_id`),
  ADD KEY `complaint_home_services_created_by_foreign` (`created_by`);

--
-- Indexes for table `complaint_replacements`
--
ALTER TABLE `complaint_replacements`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `complaint_replacements_replacement_slip_no_unique` (`replacement_slip_no`),
  ADD KEY `complaint_replacements_complaint_id_foreign` (`complaint_id`),
  ADD KEY `complaint_replacements_issued_product_id_foreign` (`issued_product_id`),
  ADD KEY `complaint_replacements_collected_damaged_product_id_foreign` (`collected_damaged_product_id`),
  ADD KEY `complaint_replacements_source_warehouse_id_foreign` (`source_warehouse_id`),
  ADD KEY `complaint_replacements_transferred_warehouse_id_foreign` (`transferred_warehouse_id`),
  ADD KEY `complaint_replacements_created_by_foreign` (`created_by`),
  ADD KEY `complaint_replacements_claimed_by_foreign` (`claimed_by`);

--
-- Indexes for table `complaint_status_logs`
--
ALTER TABLE `complaint_status_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `complaint_status_logs_complaint_id_foreign` (`complaint_id`),
  ADD KEY `complaint_status_logs_changed_by_foreign` (`changed_by`);

--
-- Indexes for table `customers`
--
ALTER TABLE `customers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `customers_customer_id_unique` (`customer_id`),
  ADD KEY `customers_branch_id_foreign` (`branch_id`);

--
-- Indexes for table `customer_ledgers`
--
ALTER TABLE `customer_ledgers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `customer_ledgers_customer_id_foreign` (`customer_id`);

--
-- Indexes for table `customer_opening_balance_histories`
--
ALTER TABLE `customer_opening_balance_histories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `customer_opening_balance_histories_customer_id_foreign` (`customer_id`),
  ADD KEY `customer_opening_balance_histories_user_id_foreign` (`user_id`);

--
-- Indexes for table `customer_payments`
--
ALTER TABLE `customer_payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `customer_payments_customer_id_foreign` (`customer_id`);

--
-- Indexes for table `customer_remaining`
--
ALTER TABLE `customer_remaining`
  ADD PRIMARY KEY (`id`),
  ADD KEY `customer_remaining_sale_id_customer_id_product_id_index` (`sale_id`,`customer_id`,`product_id`),
  ADD KEY `customer_remaining_customer_id_status_index` (`customer_id`,`status`),
  ADD KEY `customer_remaining_sale_id_index` (`sale_id`),
  ADD KEY `customer_remaining_customer_id_index` (`customer_id`),
  ADD KEY `customer_remaining_product_id_index` (`product_id`),
  ADD KEY `customer_remaining_warehouse_id_index` (`warehouse_id`),
  ADD KEY `customer_remaining_last_gatepass_id_index` (`last_gatepass_id`);

--
-- Indexes for table `damaged_stocks`
--
ALTER TABLE `damaged_stocks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `damaged_stocks_part_unique` (`branch_id`,`warehouse_id`,`product_id`,`is_part`,`part_name`),
  ADD KEY `damaged_stocks_product_id_foreign` (`product_id`),
  ADD KEY `damaged_stocks_warehouse_id_foreign` (`warehouse_id`),
  ADD KEY `damaged_stocks_branch_id_idx` (`branch_id`);

--
-- Indexes for table `damaged_stock_transfers`
--
ALTER TABLE `damaged_stock_transfers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `damaged_stock_transfers_branch_id_foreign` (`branch_id`),
  ADD KEY `damaged_stock_transfers_product_id_foreign` (`product_id`),
  ADD KEY `damaged_stock_transfers_to_warehouse_id_foreign` (`to_warehouse_id`),
  ADD KEY `damaged_stock_transfers_created_by_foreign` (`created_by`);

--
-- Indexes for table `expense_vouchers`
--
ALTER TABLE `expense_vouchers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `expense_vouchers_branch_id_index` (`branch_id`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `inward_gatepasses`
--
ALTER TABLE `inward_gatepasses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `inward_gatepasses_purchase_order_id_foreign` (`purchase_order_id`);

--
-- Indexes for table `inward_gatepass_items`
--
ALTER TABLE `inward_gatepass_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `inward_gatepass_items_inward_gatepass_id_foreign` (`inward_gatepass_id`);

--
-- Indexes for table `journal_vouchers`
--
ALTER TABLE `journal_vouchers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `journal_vouchers_jvid_unique` (`jvid`),
  ADD KEY `journal_vouchers_branch_id_index` (`branch_id`),
  ADD KEY `journal_vouchers_debit_party_id_index` (`debit_party_id`),
  ADD KEY `journal_vouchers_credit_party_id_index` (`credit_party_id`),
  ADD KEY `journal_vouchers_voucher_date_index` (`voucher_date`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  ADD KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`);

--
-- Indexes for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  ADD KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`);

--
-- Indexes for table `modules`
--
ALTER TABLE `modules`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `modules_module_name_unique` (`module_name`);

--
-- Indexes for table `narrations`
--
ALTER TABLE `narrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `notifications_booking_id_foreign` (`booking_id`),
  ADD KEY `notifications_sale_id_foreign` (`sale_id`),
  ADD KEY `notifications_created_by_foreign` (`created_by`),
  ADD KEY `notifications_notification_date_index` (`notification_date`),
  ADD KEY `notifications_status_index` (`status`),
  ADD KEY `notifications_customer_id_index` (`customer_id`),
  ADD KEY `notifications_product_id_index` (`product_id`),
  ADD KEY `notifications_warehouse_id_index` (`warehouse_id`),
  ADD KEY `notifications_branch_id_index` (`branch_id`);

--
-- Indexes for table `outward_gatepasses`
--
ALTER TABLE `outward_gatepasses`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `outward_gatepasses_gatepass_number_unique` (`gatepass_number`),
  ADD KEY `outward_gatepasses_order_id_index` (`order_id`),
  ADD KEY `outward_gatepasses_warehouse_id_index` (`warehouse_id`),
  ADD KEY `outward_gatepasses_branch_id_index` (`branch_id`);

--
-- Indexes for table `package_types`
--
ALTER TABLE `package_types`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `package_types_name_unique` (`name`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `payment_vouchers`
--
ALTER TABLE `payment_vouchers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `payment_vouchers_party_id_index` (`party_id`),
  ADD KEY `payment_vouchers_receipt_date_index` (`receipt_date`),
  ADD KEY `payment_vouchers_branch_id_index` (`branch_id`);

--
-- Indexes for table `permissions`
--
ALTER TABLE `permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`);

--
-- Indexes for table `productbookings`
--
ALTER TABLE `productbookings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `productbookings_invoice_no_unique` (`invoice_no`),
  ADD KEY `productbookings_branch_id_index` (`branch_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `products_brand_id_foreign` (`brand_id`),
  ADD KEY `products_type_id_foreign` (`type_id`),
  ADD KEY `products_branch_id_foreign` (`branch_id`);

--
-- Indexes for table `product_boms`
--
ALTER TABLE `product_boms`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `product_boms_product_id_part_id_unique` (`product_id`,`part_id`),
  ADD KEY `product_boms_part_id_foreign` (`part_id`);

--
-- Indexes for table `product_booking_items`
--
ALTER TABLE `product_booking_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_booking_items_booking_id_foreign` (`booking_id`),
  ADD KEY `product_booking_items_branch_id_index` (`branch_id`);

--
-- Indexes for table `product_discounts`
--
ALTER TABLE `product_discounts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_discounts_product_id_foreign` (`product_id`);

--
-- Indexes for table `product_type`
--
ALTER TABLE `product_type`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `product_types`
--
ALTER TABLE `product_types`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `purchases`
--
ALTER TABLE `purchases`
  ADD PRIMARY KEY (`id`),
  ADD KEY `purchases_vendor_id_index` (`vendor_id`),
  ADD KEY `purchases_branch_id_index` (`branch_id`),
  ADD KEY `purchases_created_at_index` (`created_at`);

--
-- Indexes for table `purchase_items`
--
ALTER TABLE `purchase_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `purchase_items_product_id_index` (`product_id`),
  ADD KEY `purchase_items_warehouse_id_index` (`warehouse_id`);

--
-- Indexes for table `purchase_orders`
--
ALTER TABLE `purchase_orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `purchase_orders_po_number_unique` (`po_number`),
  ADD KEY `purchase_orders_branch_id_foreign` (`branch_id`),
  ADD KEY `purchase_orders_vendor_id_foreign` (`vendor_id`),
  ADD KEY `purchase_orders_created_by_foreign` (`created_by`),
  ADD KEY `purchase_orders_warehouse_id_foreign` (`warehouse_id`);

--
-- Indexes for table `purchase_order_items`
--
ALTER TABLE `purchase_order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `purchase_order_items_purchase_order_id_foreign` (`purchase_order_id`),
  ADD KEY `purchase_order_items_product_id_foreign` (`product_id`);

--
-- Indexes for table `purchase_returns`
--
ALTER TABLE `purchase_returns`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `purchase_returns_return_invoice_unique` (`return_invoice`),
  ADD KEY `purchase_returns_vendor_id_foreign` (`vendor_id`),
  ADD KEY `purchase_returns_warehouse_id_foreign` (`warehouse_id`),
  ADD KEY `purchase_returns_purchase_id_foreign` (`purchase_id`);

--
-- Indexes for table `purchase_return_items`
--
ALTER TABLE `purchase_return_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `purchase_return_items_purchase_return_id_foreign` (`purchase_return_id`),
  ADD KEY `purchase_return_items_product_id_foreign` (`product_id`);

--
-- Indexes for table `receipts_vouchers`
--
ALTER TABLE `receipts_vouchers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `receipts_vouchers_booking_id_index` (`booking_id`),
  ADD KEY `receipts_vouchers_party_id_index` (`party_id`),
  ADD KEY `receipts_vouchers_receipt_date_index` (`receipt_date`),
  ADD KEY `receipts_vouchers_branch_id_index` (`branch_id`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `roles_name_guard_name_unique` (`name`,`guard_name`);

--
-- Indexes for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`role_id`),
  ADD KEY `role_has_permissions_role_id_foreign` (`role_id`);

--
-- Indexes for table `sales`
--
ALTER TABLE `sales`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `sales_branch_id_invoice_no_unique` (`branch_id`,`invoice_no`),
  ADD KEY `sales_status_index` (`status`),
  ADD KEY `sales_booking_id_index` (`booking_id`),
  ADD KEY `sales_customer_id_index` (`customer_id`),
  ADD KEY `sales_branch_id_index` (`branch_id`),
  ADD KEY `sales_created_at_index` (`created_at`);

--
-- Indexes for table `sales_officers`
--
ALTER TABLE `sales_officers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sales_officers_branch_id_foreign` (`branch_id`);

--
-- Indexes for table `sales_returns`
--
ALTER TABLE `sales_returns`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sales_returns_sale_id_foreign` (`sale_id`);

--
-- Indexes for table `sale_items`
--
ALTER TABLE `sale_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sale_items_sale_id_foreign` (`sale_id`),
  ADD KEY `sale_items_branch_id_index` (`branch_id`);

--
-- Indexes for table `sale_postings`
--
ALTER TABLE `sale_postings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sale_postings_source_type_source_id_index` (`source_type`,`source_id`),
  ADD KEY `sale_postings_sale_id_index` (`sale_id`),
  ADD KEY `sale_postings_product_id_index` (`product_id`);

--
-- Indexes for table `sale_settings`
--
ALTER TABLE `sale_settings`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `stocks`
--
ALTER TABLE `stocks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `stocks_unique_pair` (`branch_id`,`product_id`),
  ADD KEY `stocks_product_id_index` (`product_id`),
  ADD KEY `stocks_branch_id_index` (`branch_id`);

--
-- Indexes for table `stock_holds`
--
ALTER TABLE `stock_holds`
  ADD PRIMARY KEY (`id`),
  ADD KEY `stock_holds_sale_id_index` (`sale_id`),
  ADD KEY `stock_holds_invoice_no_index` (`invoice_no`),
  ADD KEY `stock_holds_dc_no_index` (`dc_no`),
  ADD KEY `stock_holds_product_id_index` (`product_id`),
  ADD KEY `stock_holds_warehouse_id_index` (`warehouse_id`),
  ADD KEY `stock_holds_created_at_index` (`created_at`),
  ADD KEY `stock_holds_customer_id_foreign` (`customer_id`);

--
-- Indexes for table `stock_movements`
--
ALTER TABLE `stock_movements`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sm_product_created` (`product_id`,`created_at`),
  ADD KEY `stock_movements_ref_uuid_index` (`ref_uuid`),
  ADD KEY `stock_movements_branch_id_foreign` (`branch_id`);

--
-- Indexes for table `stock_requests`
--
ALTER TABLE `stock_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `stock_requests_created_by_foreign` (`created_by`),
  ADD KEY `stock_requests_approved_by_foreign` (`approved_by`),
  ADD KEY `stock_requests_from_branch_id_index` (`from_branch_id`),
  ADD KEY `stock_requests_to_branch_id_index` (`to_branch_id`),
  ADD KEY `stock_requests_status_index` (`status`);

--
-- Indexes for table `stock_request_items`
--
ALTER TABLE `stock_request_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `stock_request_items_stock_request_id_product_id_unique` (`stock_request_id`,`product_id`),
  ADD KEY `stock_request_items_product_id_foreign` (`product_id`),
  ADD KEY `stock_request_items_from_warehouse_id_foreign` (`from_warehouse_id`),
  ADD KEY `stock_request_items_to_warehouse_id_foreign` (`to_warehouse_id`);

--
-- Indexes for table `stock_transfers`
--
ALTER TABLE `stock_transfers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `stock_transfers_from_warehouse_id_foreign` (`from_warehouse_id`),
  ADD KEY `stock_transfers_to_warehouse_id_foreign` (`to_warehouse_id`),
  ADD KEY `stock_transfers_product_id_foreign` (`product_id`),
  ADD KEY `stock_transfers_from_branch_id_foreign` (`from_branch_id`),
  ADD KEY `stock_transfers_to_branch_id_foreign` (`to_branch_id`),
  ADD KEY `stock_transfers_stock_request_id_foreign` (`stock_request_id`),
  ADD KEY `stock_transfers_approved_by_foreign` (`approved_by`);

--
-- Indexes for table `subcategories`
--
ALTER TABLE `subcategories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `subcategories_category_id_foreign` (`category_id`);

--
-- Indexes for table `transports`
--
ALTER TABLE `transports`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `units`
--
ALTER TABLE `units`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`),
  ADD KEY `users_branch_id_foreign` (`branch_id`);

--
-- Indexes for table `user_warehouses`
--
ALTER TABLE `user_warehouses`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_warehouses_user_id_warehouse_id_unique` (`user_id`,`warehouse_id`),
  ADD KEY `user_warehouses_warehouse_id_foreign` (`warehouse_id`),
  ADD KEY `user_warehouses_branch_id_foreign` (`branch_id`);

--
-- Indexes for table `vendors`
--
ALTER TABLE `vendors`
  ADD PRIMARY KEY (`id`),
  ADD KEY `vendors_branch_id_index` (`branch_id`);

--
-- Indexes for table `vendor_bilties`
--
ALTER TABLE `vendor_bilties`
  ADD PRIMARY KEY (`id`),
  ADD KEY `vendor_bilties_vendor_id_foreign` (`vendor_id`),
  ADD KEY `vendor_bilties_purchase_id_foreign` (`purchase_id`);

--
-- Indexes for table `vendor_ledgers`
--
ALTER TABLE `vendor_ledgers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `vendor_ledgers_vendor_id_foreign` (`vendor_id`);

--
-- Indexes for table `vendor_payments`
--
ALTER TABLE `vendor_payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `vendor_payments_vendor_id_foreign` (`vendor_id`);

--
-- Indexes for table `vendor_remaining`
--
ALTER TABLE `vendor_remaining`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_purchase_product` (`purchase_id`,`product_id`),
  ADD KEY `vendor_remaining_warehouse_id_foreign` (`warehouse_id`),
  ADD KEY `vendor_remaining_purchase_id_index` (`purchase_id`),
  ADD KEY `vendor_remaining_vendor_id_index` (`vendor_id`),
  ADD KEY `vendor_remaining_product_id_index` (`product_id`),
  ADD KEY `vendor_remaining_status_index` (`status`);

--
-- Indexes for table `vouchers`
--
ALTER TABLE `vouchers`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `warehouses`
--
ALTER TABLE `warehouses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `warehouses_creater_id_index` (`creater_id`);

--
-- Indexes for table `warehouse_orders`
--
ALTER TABLE `warehouse_orders`
  ADD PRIMARY KEY (`id`),
  ADD KEY `warehouse_orders_warehouse_id_foreign` (`warehouse_id`),
  ADD KEY `warehouse_orders_customer_id_foreign` (`customer_id`),
  ADD KEY `warehouse_orders_sale_id_foreign` (`sale_id`),
  ADD KEY `warehouse_orders_branch_id_foreign` (`branch_id`);

--
-- Indexes for table `warehouse_order_items`
--
ALTER TABLE `warehouse_order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `warehouse_order_items_warehouse_order_id_index` (`warehouse_order_id`),
  ADD KEY `warehouse_order_items_sale_item_id_index` (`sale_item_id`),
  ADD KEY `warehouse_order_items_product_id_index` (`product_id`),
  ADD KEY `warehouse_order_items_warehouse_id_index` (`warehouse_id`);

--
-- Indexes for table `warehouse_stocks`
--
ALTER TABLE `warehouse_stocks`
  ADD PRIMARY KEY (`id`),
  ADD KEY `warehouse_stocks_product_id_index` (`product_id`),
  ADD KEY `warehouse_stocks_branch_id_index` (`branch_id`),
  ADD KEY `warehouse_stocks_warehouse_id_index` (`warehouse_id`);

--
-- Indexes for table `zones`
--
ALTER TABLE `zones`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `accounts`
--
ALTER TABLE `accounts`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `account_edit_histories`
--
ALTER TABLE `account_edit_histories`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `account_heads`
--
ALTER TABLE `account_heads`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `account_ledger_entries`
--
ALTER TABLE `account_ledger_entries`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `branches`
--
ALTER TABLE `branches`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `branch_accounts`
--
ALTER TABLE `branch_accounts`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `branch_product_codes`
--
ALTER TABLE `branch_product_codes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `branch_transactions`
--
ALTER TABLE `branch_transactions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `branch_warehouse`
--
ALTER TABLE `branch_warehouse`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `brands`
--
ALTER TABLE `brands`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=37;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `chart_of_accounts`
--
ALTER TABLE `chart_of_accounts`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `complaints`
--
ALTER TABLE `complaints`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `complaint_home_services`
--
ALTER TABLE `complaint_home_services`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `complaint_replacements`
--
ALTER TABLE `complaint_replacements`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `complaint_status_logs`
--
ALTER TABLE `complaint_status_logs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `customers`
--
ALTER TABLE `customers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=129;

--
-- AUTO_INCREMENT for table `customer_ledgers`
--
ALTER TABLE `customer_ledgers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=55;

--
-- AUTO_INCREMENT for table `customer_opening_balance_histories`
--
ALTER TABLE `customer_opening_balance_histories`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `customer_payments`
--
ALTER TABLE `customer_payments`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `customer_remaining`
--
ALTER TABLE `customer_remaining`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `damaged_stocks`
--
ALTER TABLE `damaged_stocks`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `damaged_stock_transfers`
--
ALTER TABLE `damaged_stock_transfers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `expense_vouchers`
--
ALTER TABLE `expense_vouchers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `inward_gatepasses`
--
ALTER TABLE `inward_gatepasses`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `inward_gatepass_items`
--
ALTER TABLE `inward_gatepass_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `journal_vouchers`
--
ALTER TABLE `journal_vouchers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=207;

--
-- AUTO_INCREMENT for table `modules`
--
ALTER TABLE `modules`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=50;

--
-- AUTO_INCREMENT for table `narrations`
--
ALTER TABLE `narrations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `outward_gatepasses`
--
ALTER TABLE `outward_gatepasses`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `package_types`
--
ALTER TABLE `package_types`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `payment_vouchers`
--
ALTER TABLE `payment_vouchers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `permissions`
--
ALTER TABLE `permissions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=181;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `productbookings`
--
ALTER TABLE `productbookings`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1331;

--
-- AUTO_INCREMENT for table `product_boms`
--
ALTER TABLE `product_boms`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `product_booking_items`
--
ALTER TABLE `product_booking_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=51;

--
-- AUTO_INCREMENT for table `product_discounts`
--
ALTER TABLE `product_discounts`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `product_type`
--
ALTER TABLE `product_type`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `product_types`
--
ALTER TABLE `product_types`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `purchases`
--
ALTER TABLE `purchases`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `purchase_items`
--
ALTER TABLE `purchase_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `purchase_orders`
--
ALTER TABLE `purchase_orders`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `purchase_order_items`
--
ALTER TABLE `purchase_order_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `purchase_returns`
--
ALTER TABLE `purchase_returns`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `purchase_return_items`
--
ALTER TABLE `purchase_return_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `receipts_vouchers`
--
ALTER TABLE `receipts_vouchers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `roles`
--
ALTER TABLE `roles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `sales`
--
ALTER TABLE `sales`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `sales_officers`
--
ALTER TABLE `sales_officers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `sales_returns`
--
ALTER TABLE `sales_returns`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sale_items`
--
ALTER TABLE `sale_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=77;

--
-- AUTO_INCREMENT for table `sale_postings`
--
ALTER TABLE `sale_postings`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sale_settings`
--
ALTER TABLE `sale_settings`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `stocks`
--
ALTER TABLE `stocks`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=44;

--
-- AUTO_INCREMENT for table `stock_holds`
--
ALTER TABLE `stock_holds`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `stock_movements`
--
ALTER TABLE `stock_movements`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=82;

--
-- AUTO_INCREMENT for table `stock_requests`
--
ALTER TABLE `stock_requests`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `stock_request_items`
--
ALTER TABLE `stock_request_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `stock_transfers`
--
ALTER TABLE `stock_transfers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `subcategories`
--
ALTER TABLE `subcategories`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `transports`
--
ALTER TABLE `transports`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `units`
--
ALTER TABLE `units`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `user_warehouses`
--
ALTER TABLE `user_warehouses`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT for table `vendors`
--
ALTER TABLE `vendors`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `vendor_bilties`
--
ALTER TABLE `vendor_bilties`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `vendor_ledgers`
--
ALTER TABLE `vendor_ledgers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `vendor_payments`
--
ALTER TABLE `vendor_payments`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `vendor_remaining`
--
ALTER TABLE `vendor_remaining`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `vouchers`
--
ALTER TABLE `vouchers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `warehouses`
--
ALTER TABLE `warehouses`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `warehouse_orders`
--
ALTER TABLE `warehouse_orders`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `warehouse_order_items`
--
ALTER TABLE `warehouse_order_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `warehouse_stocks`
--
ALTER TABLE `warehouse_stocks`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=66;

--
-- AUTO_INCREMENT for table `zones`
--
ALTER TABLE `zones`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

-- --------------------------------------------------------

--
-- Structure for view `v_stock_onhand`
--
DROP TABLE IF EXISTS `v_stock_onhand`;

CREATE ALGORITHM=UNDEFINED DEFINER=`binsult1_faisal`@`localhost` SQL SECURITY DEFINER VIEW `v_stock_onhand`  AS SELECT `stock_movements`.`product_id` AS `product_id`, round(coalesce(sum((case when (`stock_movements`.`type` in ('in','assembly_in')) then abs(`stock_movements`.`qty`) when (`stock_movements`.`type` in ('out','assembly_out')) then -(abs(`stock_movements`.`qty`)) when (`stock_movements`.`type` = 'adjustment') then `stock_movements`.`qty` else 0 end)),0),3) AS `onhand_qty` FROM `stock_movements` GROUP BY `stock_movements`.`product_id` ;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `accounts`
--
ALTER TABLE `accounts`
  ADD CONSTRAINT `accounts_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `accounts_head_id_foreign` FOREIGN KEY (`head_id`) REFERENCES `account_heads` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `account_edit_histories`
--
ALTER TABLE `account_edit_histories`
  ADD CONSTRAINT `account_edit_histories_account_id_foreign` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `account_edit_histories_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `account_ledger_entries`
--
ALTER TABLE `account_ledger_entries`
  ADD CONSTRAINT `account_ledger_entries_account_id_foreign` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `account_ledger_entries_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `branch_accounts`
--
ALTER TABLE `branch_accounts`
  ADD CONSTRAINT `branch_accounts_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `branch_product_codes`
--
ALTER TABLE `branch_product_codes`
  ADD CONSTRAINT `branch_product_codes_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `branch_product_codes_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `branch_transactions`
--
ALTER TABLE `branch_transactions`
  ADD CONSTRAINT `branch_transactions_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `branch_transactions_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `branch_transactions_related_branch_id_foreign` FOREIGN KEY (`related_branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `branch_warehouse`
--
ALTER TABLE `branch_warehouse`
  ADD CONSTRAINT `branch_warehouse_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `branch_warehouse_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `complaints`
--
ALTER TABLE `complaints`
  ADD CONSTRAINT `complaints_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaints_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaints_customer_id_foreign` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaints_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaints_resolved_by_foreign` FOREIGN KEY (`resolved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `complaint_home_services`
--
ALTER TABLE `complaint_home_services`
  ADD CONSTRAINT `complaint_home_services_complaint_id_foreign` FOREIGN KEY (`complaint_id`) REFERENCES `complaints` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `complaint_home_services_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `complaint_replacements`
--
ALTER TABLE `complaint_replacements`
  ADD CONSTRAINT `complaint_replacements_claimed_by_foreign` FOREIGN KEY (`claimed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaint_replacements_collected_damaged_product_id_foreign` FOREIGN KEY (`collected_damaged_product_id`) REFERENCES `products` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaint_replacements_complaint_id_foreign` FOREIGN KEY (`complaint_id`) REFERENCES `complaints` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `complaint_replacements_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaint_replacements_issued_product_id_foreign` FOREIGN KEY (`issued_product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `complaint_replacements_source_warehouse_id_foreign` FOREIGN KEY (`source_warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaint_replacements_transferred_warehouse_id_foreign` FOREIGN KEY (`transferred_warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `complaint_status_logs`
--
ALTER TABLE `complaint_status_logs`
  ADD CONSTRAINT `complaint_status_logs_changed_by_foreign` FOREIGN KEY (`changed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaint_status_logs_complaint_id_foreign` FOREIGN KEY (`complaint_id`) REFERENCES `complaints` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `customers`
--
ALTER TABLE `customers`
  ADD CONSTRAINT `customers_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `customer_ledgers`
--
ALTER TABLE `customer_ledgers`
  ADD CONSTRAINT `customer_ledgers_customer_id_foreign` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `customer_opening_balance_histories`
--
ALTER TABLE `customer_opening_balance_histories`
  ADD CONSTRAINT `customer_opening_balance_histories_customer_id_foreign` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `customer_opening_balance_histories_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `customer_payments`
--
ALTER TABLE `customer_payments`
  ADD CONSTRAINT `customer_payments_customer_id_foreign` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `customer_remaining`
--
ALTER TABLE `customer_remaining`
  ADD CONSTRAINT `customer_remaining_customer_id_foreign` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `customer_remaining_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `customer_remaining_sale_id_foreign` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `customer_remaining_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `damaged_stocks`
--
ALTER TABLE `damaged_stocks`
  ADD CONSTRAINT `damaged_stocks_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `damaged_stocks_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `damaged_stocks_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `damaged_stock_transfers`
--
ALTER TABLE `damaged_stock_transfers`
  ADD CONSTRAINT `damaged_stock_transfers_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `damaged_stock_transfers_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `damaged_stock_transfers_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `damaged_stock_transfers_to_warehouse_id_foreign` FOREIGN KEY (`to_warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `inward_gatepasses`
--
ALTER TABLE `inward_gatepasses`
  ADD CONSTRAINT `inward_gatepasses_purchase_order_id_foreign` FOREIGN KEY (`purchase_order_id`) REFERENCES `purchase_orders` (`id`);

--
-- Constraints for table `inward_gatepass_items`
--
ALTER TABLE `inward_gatepass_items`
  ADD CONSTRAINT `inward_gatepass_items_inward_gatepass_id_foreign` FOREIGN KEY (`inward_gatepass_id`) REFERENCES `inward_gatepasses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_booking_id_foreign` FOREIGN KEY (`booking_id`) REFERENCES `productbookings` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `notifications_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `notifications_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `notifications_customer_id_foreign` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `notifications_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `notifications_sale_id_foreign` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `notifications_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `outward_gatepasses`
--
ALTER TABLE `outward_gatepasses`
  ADD CONSTRAINT `outward_gatepasses_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `products_brand_id_foreign` FOREIGN KEY (`brand_id`) REFERENCES `brands` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `products_type_id_foreign` FOREIGN KEY (`type_id`) REFERENCES `product_types` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `product_boms`
--
ALTER TABLE `product_boms`
  ADD CONSTRAINT `product_boms_part_id_foreign` FOREIGN KEY (`part_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `product_boms_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `product_booking_items`
--
ALTER TABLE `product_booking_items`
  ADD CONSTRAINT `product_booking_items_booking_id_foreign` FOREIGN KEY (`booking_id`) REFERENCES `productbookings` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `product_discounts`
--
ALTER TABLE `product_discounts`
  ADD CONSTRAINT `product_discounts_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `purchase_items`
--
ALTER TABLE `purchase_items`
  ADD CONSTRAINT `purchase_items_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `purchase_orders`
--
ALTER TABLE `purchase_orders`
  ADD CONSTRAINT `purchase_orders_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  ADD CONSTRAINT `purchase_orders_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `purchase_orders_vendor_id_foreign` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`),
  ADD CONSTRAINT `purchase_orders_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`);

--
-- Constraints for table `purchase_order_items`
--
ALTER TABLE `purchase_order_items`
  ADD CONSTRAINT `purchase_order_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  ADD CONSTRAINT `purchase_order_items_purchase_order_id_foreign` FOREIGN KEY (`purchase_order_id`) REFERENCES `purchase_orders` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `purchase_returns`
--
ALTER TABLE `purchase_returns`
  ADD CONSTRAINT `purchase_returns_purchase_id_foreign` FOREIGN KEY (`purchase_id`) REFERENCES `purchases` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `purchase_returns_vendor_id_foreign` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `purchase_returns_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `purchase_return_items`
--
ALTER TABLE `purchase_return_items`
  ADD CONSTRAINT `purchase_return_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `purchase_return_items_purchase_return_id_foreign` FOREIGN KEY (`purchase_return_id`) REFERENCES `purchase_returns` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `sales`
--
ALTER TABLE `sales`
  ADD CONSTRAINT `sales_booking_id_foreign` FOREIGN KEY (`booking_id`) REFERENCES `productbookings` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `sales_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE RESTRICT;

--
-- Constraints for table `sales_officers`
--
ALTER TABLE `sales_officers`
  ADD CONSTRAINT `sales_officers_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `sales_returns`
--
ALTER TABLE `sales_returns`
  ADD CONSTRAINT `sales_returns_sale_id_foreign` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `sale_items`
--
ALTER TABLE `sale_items`
  ADD CONSTRAINT `sale_items_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `sale_items_sale_id_foreign` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `sale_postings`
--
ALTER TABLE `sale_postings`
  ADD CONSTRAINT `sale_postings_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `sale_postings_sale_id_foreign` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `stock_holds`
--
ALTER TABLE `stock_holds`
  ADD CONSTRAINT `stock_holds_customer_id_foreign` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `stock_holds_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_holds_sale_id_foreign` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_holds_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `stock_movements`
--
ALTER TABLE `stock_movements`
  ADD CONSTRAINT `stock_movements_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_movements_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `stock_requests`
--
ALTER TABLE `stock_requests`
  ADD CONSTRAINT `stock_requests_approved_by_foreign` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `stock_requests_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `stock_requests_from_branch_id_foreign` FOREIGN KEY (`from_branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_requests_to_branch_id_foreign` FOREIGN KEY (`to_branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `stock_request_items`
--
ALTER TABLE `stock_request_items`
  ADD CONSTRAINT `stock_request_items_from_warehouse_id_foreign` FOREIGN KEY (`from_warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `stock_request_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_request_items_stock_request_id_foreign` FOREIGN KEY (`stock_request_id`) REFERENCES `stock_requests` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_request_items_to_warehouse_id_foreign` FOREIGN KEY (`to_warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `stock_transfers`
--
ALTER TABLE `stock_transfers`
  ADD CONSTRAINT `stock_transfers_approved_by_foreign` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `stock_transfers_from_branch_id_foreign` FOREIGN KEY (`from_branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `stock_transfers_from_warehouse_id_foreign` FOREIGN KEY (`from_warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_transfers_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_transfers_stock_request_id_foreign` FOREIGN KEY (`stock_request_id`) REFERENCES `stock_requests` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `stock_transfers_to_branch_id_foreign` FOREIGN KEY (`to_branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `stock_transfers_to_warehouse_id_foreign` FOREIGN KEY (`to_warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `subcategories`
--
ALTER TABLE `subcategories`
  ADD CONSTRAINT `subcategories_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`);

--
-- Constraints for table `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `users_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_warehouses`
--
ALTER TABLE `user_warehouses`
  ADD CONSTRAINT `user_warehouses_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `user_warehouses_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_warehouses_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `vendor_bilties`
--
ALTER TABLE `vendor_bilties`
  ADD CONSTRAINT `vendor_bilties_purchase_id_foreign` FOREIGN KEY (`purchase_id`) REFERENCES `purchases` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `vendor_bilties_vendor_id_foreign` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `vendor_ledgers`
--
ALTER TABLE `vendor_ledgers`
  ADD CONSTRAINT `vendor_ledgers_vendor_id_foreign` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `vendor_payments`
--
ALTER TABLE `vendor_payments`
  ADD CONSTRAINT `vendor_payments_vendor_id_foreign` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `vendor_remaining`
--
ALTER TABLE `vendor_remaining`
  ADD CONSTRAINT `vendor_remaining_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `vendor_remaining_purchase_id_foreign` FOREIGN KEY (`purchase_id`) REFERENCES `purchases` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `vendor_remaining_vendor_id_foreign` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `vendor_remaining_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `warehouse_orders`
--
ALTER TABLE `warehouse_orders`
  ADD CONSTRAINT `warehouse_orders_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `warehouse_orders_customer_id_foreign` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `warehouse_orders_sale_id_foreign` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `warehouse_orders_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `warehouse_order_items`
--
ALTER TABLE `warehouse_order_items`
  ADD CONSTRAINT `warehouse_order_items_warehouse_order_id_foreign` FOREIGN KEY (`warehouse_order_id`) REFERENCES `warehouse_orders` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `warehouse_stocks`
--
ALTER TABLE `warehouse_stocks`
  ADD CONSTRAINT `warehouse_stocks_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `warehouse_stocks_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `warehouse_stocks_warehouse_id_foreign` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
