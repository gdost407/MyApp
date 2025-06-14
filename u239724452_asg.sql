-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Jan 10, 2025 at 06:41 AM
-- Server version: 10.11.10-MariaDB
-- PHP Version: 7.2.34

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `u239724452_asg`
--

-- --------------------------------------------------------

--
-- Table structure for table `calendar`
--

CREATE TABLE `calendar` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL DEFAULT 1,
  `date` date NOT NULL DEFAULT current_timestamp(),
  `title` text DEFAULT NULL,
  `description` text DEFAULT NULL,
  `repeat_this` enum('Once','Daily','Monthly','Yearly') NOT NULL DEFAULT 'Yearly',
  `type` enum('Birthday','Anniversary','Event','ToDo') NOT NULL DEFAULT 'Event',
  `created` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `calendar`
--

INSERT INTO `calendar` (`id`, `user_id`, `date`, `title`, `description`, `repeat_this`, `type`, `created`) VALUES
(1, 2, '1997-03-04', 'Aniket Golhar', 'Owner of ASG', 'Yearly', 'Birthday', '2024-02-25 12:58:46'),
(2, 2, '1991-01-28', 'Megha Tai', 'Now become a Narad', 'Yearly', 'Birthday', '2024-02-27 10:07:39'),
(3, 2, '1985-09-03', 'Ashwini Tai', 'Now become a Bari', 'Yearly', 'Birthday', '2024-02-27 10:09:33'),
(4, 2, '1991-09-03', 'Kailas Narad', 'Bhauji Allipur', 'Yearly', 'Birthday', '2024-02-27 10:10:17'),
(5, 2, '2023-02-27', 'Wade', 'Shubham & Sujata', 'Yearly', 'Anniversary', '2024-02-27 10:11:06'),
(6, 2, '2023-01-27', 'Golar', 'Shubham & Shiwani', 'Yearly', 'Anniversary', '2024-02-27 10:11:39'),
(7, 3, '1996-02-27', 'Aarti', 'Never miss', 'Yearly', 'Birthday', '2024-02-27 17:29:44'),
(8, 3, '2024-05-12', 'Love first', 'Started loving from my side', 'Yearly', 'Event', '2024-02-27 17:30:57'),
(9, 3, '2023-05-12', 'First Meet', 'We meet after long time', 'Yearly', 'Event', '2024-02-27 17:32:05'),
(10, 3, '2022-11-17', 'First Call', 'I call him', 'Yearly', 'Event', '2024-02-27 17:34:55'),
(11, 3, '2023-11-30', 'Bone Break', 'Everything is broken, FULL STOP', 'Yearly', 'Event', '2024-02-27 17:36:41'),
(12, 2, '1988-02-28', 'Pravin Lichade', 'Real date is 29', 'Yearly', 'Birthday', '2024-02-29 15:25:58'),
(13, 1, '2024-03-08', 'Mahashivratri', 'Shiv Parwati Shubhvivah', 'Once', 'Event', '2024-03-01 03:05:39'),
(14, 1, '2024-03-25', 'Holi', 'Rango ka tyohar', 'Once', 'Event', '2024-03-01 03:06:24'),
(15, 1, '2024-01-26', 'Republic Day', 'India acquire voting', 'Yearly', 'Event', '2024-03-01 04:15:24'),
(16, 1, '2024-08-15', 'Independence Day', 'India will independent', 'Yearly', 'Event', '2024-03-01 04:16:15'),
(17, 1, '2024-04-23', 'Hanuman Bday', 'Birthday of my life partner', 'Once', 'Event', '2024-03-01 04:18:18'),
(18, 1, '2024-04-09', 'Gudipadwa', 'Marathi New Year', 'Once', 'Event', '2024-03-01 04:19:15'),
(19, 2, '1995-04-04', 'Shubham Bawankule', 'Pulgaon', 'Yearly', 'Birthday', '2024-03-03 11:47:46'),
(20, 2, '1956-05-27', 'Suresh Golhar', 'my family', 'Yearly', 'Birthday', '2024-03-05 04:04:42'),
(21, 2, '1995-03-06', 'Sujata wade', 'vahini before gulhane', 'Yearly', 'Birthday', '2024-03-06 01:15:00'),
(22, 2, '1991-03-15', 'Aprna Ruikar', 'Vahini, Wife of Dinesh Dada', 'Yearly', 'Birthday', '2024-03-15 04:17:30'),
(23, 2, '2016-03-20', 'Pimpalkar', 'Priya & Ritesh Pimpalkar', 'Yearly', 'Anniversary', '2024-03-20 11:29:26'),
(24, 1, '2024-04-11', 'Ramjan Ed', 'Ed Mubarak', 'Once', 'Event', '2024-04-04 03:15:37'),
(25, 1, '2024-04-17', 'Ram Navmi', 'Born Day of Load Rama', 'Once', 'Event', '2024-04-12 07:43:27'),
(26, 1, '2024-08-09', 'Nag Panchami', 'Shrawann mas', 'Once', 'Event', '2024-04-12 07:44:52'),
(27, 1, '2024-08-19', 'Raksha Bandhan', 'Love of brother & sister', 'Once', 'Event', '2024-04-12 07:45:46'),
(28, 1, '2024-08-26', 'Janmashtami', 'Born day of load Krishna', 'Once', 'Event', '2024-04-12 07:46:40'),
(29, 1, '2024-09-07', 'Ganesh Chaturthi', 'Vighanharta', 'Once', 'Event', '2024-04-12 07:48:44'),
(30, 1, '2024-10-03', 'Navratri', 'Festival of narishakti', 'Once', 'Event', '2024-04-12 07:49:59'),
(31, 1, '2024-10-12', 'Dusshera', 'Wining of light', 'Once', 'Event', '2024-04-12 07:52:04'),
(32, 1, '2024-10-29', 'Dhanteras', 'Starting of Diwali', 'Once', 'Event', '2024-04-12 07:53:10'),
(33, 1, '2024-11-01', 'Diwali', 'Festival of light', 'Once', 'Event', '2024-04-12 07:54:32'),
(34, 1, '2024-11-03', 'Bhai Dooj', 'Love of sister', 'Once', 'Event', '2024-04-12 07:55:12'),
(35, 2, '1963-04-23', 'Aai', 'Sunanda Golhar', 'Yearly', 'Birthday', '2024-04-23 01:12:08'),
(36, 2, '2008-04-15', 'Adde', 'Roshani Vinod Adde', 'Yearly', 'Anniversary', '2024-04-23 04:02:59'),
(37, 2, '1985-11-27', 'Roshani Tai', 'Adde', 'Yearly', 'Birthday', '2024-04-23 04:04:29'),
(38, 2, '2002-05-21', 'Om adde', 'From Tuljapur', 'Yearly', 'Birthday', '2024-05-21 23:49:43'),
(39, 2, '1980-05-20', 'Golhar', 'Sunanda Suresh golhar', 'Yearly', 'Anniversary', '2024-05-21 23:50:41'),
(40, 2, '2019-05-22', 'Mayank', 'Pimpalkar Bhanja', 'Yearly', 'Birthday', '2024-05-22 02:50:23'),
(41, 2, '1995-07-27', 'Pratiksha Golar', 'Mahakalkar', 'Yearly', 'Birthday', '2024-07-27 04:45:32'),
(42, 2, '1996-07-27', 'Pritam Ikhar', 'Khannapur', 'Yearly', 'Birthday', '2024-07-27 04:46:12'),
(43, 2, '1996-05-10', 'Sameer Shinde', 'Hinganghat', 'Yearly', 'Birthday', '2024-07-27 04:52:09'),
(44, 2, '1995-07-09', 'Nikhil Bamnote', 'Shiwaji Colony, Pulgaon', 'Yearly', 'Birthday', '2024-07-27 04:54:02'),
(45, 2, '1989-08-01', 'Priya Tai', 'Now become a Pimpalkar', 'Yearly', 'Birthday', '2024-07-27 04:57:49'),
(46, 2, '1981-07-29', 'Sanju Bari', 'Bhauji', 'Yearly', 'Birthday', '2024-07-29 03:53:08'),
(47, 2, '1995-08-15', 'Madhusudan', 'Chawat, Hinganghat', 'Yearly', 'Birthday', '2024-08-15 05:53:56'),
(48, 2, '2000-08-16', 'Snehal Uike', 'Amrawati', 'Yearly', 'Birthday', '2024-08-16 05:36:44'),
(49, 2, '2001-02-08', 'Dimpal', 'Mute, from Madni', 'Yearly', 'Birthday', '2024-09-01 18:26:57'),
(50, 2, '1994-09-10', 'Shubham', 'Golar, Nagpur', 'Yearly', 'Birthday', '2024-09-11 07:18:02'),
(51, 2, '2022-10-10', 'Bari', 'Ashwini & Sanju Bari, Wardha', 'Yearly', 'Anniversary', '2024-10-06 12:30:42'),
(52, 2, '1996-10-12', 'Pawan Koparkar', 'Sindi Rly', 'Yearly', 'Birthday', '2024-10-12 07:18:08'),
(53, 2, '2004-10-18', 'Nishika', 'Adde, Bhachi - Kasarkhed', 'Yearly', 'Birthday', '2024-10-19 03:27:00'),
(54, 2, '2006-10-19', 'Ruchika', 'Adde, Bhachi - Kasarkheda', 'Yearly', 'Birthday', '2024-10-19 03:27:35'),
(55, 2, '2024-10-28', 'Swamini', 'Narad, Bhachi - Allipur', 'Yearly', 'Birthday', '2024-10-28 14:51:17'),
(56, 2, '1998-11-05', 'Vaishnavi', 'Adde, Tuljapur', 'Yearly', 'Birthday', '2024-11-05 06:45:10'),
(57, 1, '2024-12-25', 'Krismas', 'Birthday of eshu', 'Yearly', 'Event', '2024-12-04 04:41:26'),
(58, 2, '1999-12-08', 'Prachi', 'Dukare, Wani', 'Yearly', 'Birthday', '2024-12-08 09:32:01'),
(59, 2, '2005-12-08', 'Ambika', 'Golar, Wani', 'Yearly', 'Birthday', '2024-12-08 09:32:35'),
(60, 2, '1985-01-02', 'Jayshree', 'Lichade, Mami Bondsula', 'Yearly', 'Birthday', '2025-01-02 01:57:23');

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE `user` (
  `id` int(11) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password` varchar(100) DEFAULT NULL,
  `spass` varchar(50) DEFAULT NULL,
  `dob` date NOT NULL DEFAULT current_timestamp(),
  `address` text DEFAULT NULL,
  `state` varchar(50) DEFAULT NULL,
  `city` varchar(50) DEFAULT NULL,
  `pincode` varchar(6) DEFAULT NULL,
  `latitude` varchar(50) DEFAULT NULL,
  `longitude` varchar(50) DEFAULT NULL,
  `mobile` varchar(10) DEFAULT NULL,
  `profile` text DEFAULT NULL,
  `month_limit` int(11) NOT NULL DEFAULT 10000,
  `created` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user`
--

INSERT INTO `user` (`id`, `name`, `email`, `password`, `spass`, `dob`, `address`, `state`, `city`, `pincode`, `latitude`, `longitude`, `mobile`, `profile`, `month_limit`, `created`) VALUES
(1, 'ASG', 'asg@gmail.com', '9dbbae8b0159030ac238af0985c3ad65', 'aniket', '1997-03-04', 'Shende-Lay-Out, Ward no 3', 'Maharashtra', 'Pulgaon', '442302', '20.7153248', '78.3082921', '9049611445', 'assets/Profile/a2e0d72e909b87677a56833007788a4e.jpeg', 10000, '2024-02-27 20:32:24'),
(2, 'Aniket S Golhar', 'golharaniket07@gmail.com', '9dbbae8b0159030ac238af0985c3ad65', 'aniket', '1996-03-04', 'Shivaji Colony, Pulgaon, Maharashtra, India', 'Maharashtra', 'Pulgaon', '442302', '20.7308022', '78.31736409999999', '9049611445', 'assets/Profile/a2e0d72e909b87677a56833007788a4e.jpeg', 11000, '2024-03-05 14:14:32'),
(3, 'A A G', 'aag@gmail.com', '3da6d380072b2669166030c3e251a86e', 'Aarti@27', '1996-02-27', NULL, NULL, NULL, NULL, '20.7153248', '78.3082921', '9923517473', NULL, 10000, '2024-02-27 17:28:19'),
(4, 'Vaishnavi Nimje', 'vaishnonimje13@gmail.com', '6e677fe703cba1f6a4a44db8596e505e', 'anvi1304', '1999-10-13', 'Nachangaon Road pulgaon', 'India', 'Wardha', '442302', '20.721627', '78.332076', '9561101456', NULL, 10000, '2024-02-28 12:01:50'),
(5, 'Madhusudan Chawat', 'madhusudanchawat@gmail.com', '3445ffd1beb7f12b8c6c58ba9d202684', 'Maddy@123', '2024-03-03', NULL, NULL, NULL, NULL, '20.721627', '78.332076', NULL, NULL, 10000, '2024-03-03 12:42:31'),
(6, 'Test Lockene', 'dealerlockene@gmail.com', 'e10adc3949ba59abbe56e057f20f883e', '123456', '2024-03-06', NULL, NULL, NULL, NULL, '20.721627', '78.332076', NULL, NULL, 10000, '2024-03-06 13:26:57'),
(7, 'Yash Linganwar', 'yash123linganwar@gmail.com', '2dc3379d719f0db1d38169764ccaa744', 'Yash@2212', '2024-08-29', NULL, NULL, NULL, NULL, '20.721627', '78.332076', NULL, NULL, 10000, '2024-08-29 07:08:38'),
(8, ' ', '', 'd41d8cd98f00b204e9800998ecf8427e', '', '2024-11-22', NULL, NULL, NULL, NULL, '', '', NULL, NULL, 10000, '2024-11-22 19:19:08');

-- --------------------------------------------------------

--
-- Table structure for table `wallet`
--

CREATE TABLE `wallet` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL DEFAULT 1,
  `date` date NOT NULL DEFAULT current_timestamp(),
  `type` enum('Credit','Debit') NOT NULL DEFAULT 'Debit',
  `bank` varchar(20) NOT NULL DEFAULT 'Wallet',
  `amount` int(11) NOT NULL DEFAULT 0,
  `perticular` text DEFAULT NULL,
  `perticular_type` varchar(50) NOT NULL DEFAULT 'Other',
  `karaz` int(11) NOT NULL DEFAULT 0,
  `karaz_user` varchar(255) DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;

--
-- Dumping data for table `wallet`
--

INSERT INTO `wallet` (`id`, `user_id`, `date`, `type`, `bank`, `amount`, `perticular`, `perticular_type`, `karaz`, `karaz_user`, `created`) VALUES
(1, 2, '2024-01-27', 'Credit', 'Kotal 811', 29092, 'Balance', 'Bank', 0, NULL, '2024-02-25 14:19:42'),
(2, 2, '2024-02-14', 'Credit', 'Kotal 811', 23967, 'Jan24 Payment', 'Salary', 0, NULL, '2024-02-25 14:20:24'),
(3, 2, '2024-01-27', 'Credit', 'BOI', 11815, 'Balance', 'Bank', 0, NULL, '2024-02-25 14:21:16'),
(4, 2, '2024-02-01', 'Debit', 'BOI', 1770, 'Feb24 Rent', 'Other', 0, NULL, '2024-02-25 14:21:51'),
(5, 2, '2024-02-26', 'Debit', 'BOI', 6700, 'Dr. Dhage Fees', 'Medical', 0, NULL, '2024-02-26 09:43:57'),
(6, 2, '2024-02-28', 'Debit', 'Kotal 811', 20000, 'Boi trasfer', 'Bank', 0, NULL, '2024-02-28 04:30:31'),
(7, 2, '2024-02-28', 'Credit', 'BOI', 20000, 'Kotak trasfer', 'Bank', 0, NULL, '2024-02-28 04:30:52'),
(8, 2, '2024-03-03', 'Debit', 'BOI', 1500, 'March room rent', 'Other', 0, NULL, '2024-03-03 11:27:45'),
(9, 2, '2024-03-05', 'Debit', 'BOI', 212, 'Airtel Recharge', 'Recharge', 0, NULL, '2024-03-05 08:14:16'),
(10, 2, '2024-03-05', 'Debit', 'BOI', 108, 'Baba BSNL recharge', 'Recharge', 0, NULL, '2024-03-05 09:42:14'),
(11, 2, '2024-03-06', 'Debit', 'BOI', 720, 'Vi recharge', 'Recharge', 0, NULL, '2024-03-06 10:25:42'),
(12, 2, '2024-03-06', 'Debit', 'BOI', 18, 'SMS charges', 'Other', 0, NULL, '2024-03-06 15:07:42'),
(13, 2, '2024-03-11', 'Credit', 'Kotal 811', 19110, 'Feb24 Payment', 'Salary', 0, NULL, '2024-03-11 11:04:57'),
(14, 2, '2024-03-11', 'Debit', 'Kotal 811', 10000, 'Trasfer to Baba', 'Bank', 0, NULL, '2024-03-11 11:05:21'),
(15, 2, '2024-03-13', 'Debit', 'Kotal 811', 39000, 'HP 15s laptop', 'Other', 0, NULL, '2024-03-13 13:47:40'),
(16, 2, '2024-04-02', 'Debit', 'BOI', 1500, 'April 24 Room Rent', 'Other', 0, NULL, '2024-04-02 11:11:13'),
(17, 2, '2024-04-02', 'Debit', 'BOI', 211, 'Airtel Recharge', 'Recharge', 0, NULL, '2024-04-02 16:21:20'),
(18, 2, '2024-04-10', 'Credit', 'Kotal 811', 20953, 'March 24 Payment', 'Salary', 0, NULL, '2024-04-10 10:46:38'),
(19, 2, '2024-04-14', 'Debit', 'Kotal 811', 5000, 'Give to megha tai', 'Other', 1, 'Megha Narad', '2024-04-14 12:42:08'),
(20, 2, '2024-04-19', 'Credit', 'BOI', 1500, 'OpenUi Development Payment', 'Other', 0, NULL, '2024-04-19 12:04:42'),
(21, 2, '2024-04-30', 'Debit', 'BOI', 499, 'VN Saree', 'Clothes', 0, NULL, '2024-04-30 06:51:55'),
(22, 2, '2024-04-30', 'Debit', 'BOI', 211, 'Airtel Recharge', 'Recharge', 0, NULL, '2024-05-06 04:52:14'),
(23, 2, '2024-05-01', 'Debit', 'BOI', 39, 'Airtel Data Recharge', 'Recharge', 0, NULL, '2024-05-06 04:52:53'),
(24, 2, '2024-05-02', 'Debit', 'BOI', 100, 'Yash Linganwar Loan', 'Other', 0, NULL, '2024-05-06 04:53:39'),
(25, 2, '2024-05-02', 'Debit', 'BOI', 1500, 'May24 rent', 'Other', 0, NULL, '2024-05-06 04:53:55'),
(26, 2, '2024-05-08', 'Debit', 'BOI', 200, 'Cutting', 'Other', 0, NULL, '2024-05-08 13:58:26'),
(27, 2, '2024-05-13', 'Credit', 'BOI', 3000, 'From megha tai', 'Other', 1, 'Megha Narad', '2024-05-13 08:40:34'),
(28, 2, '2024-05-14', 'Credit', 'Kotal 811', 19133, 'April24 payment', 'Salary', 0, NULL, '2024-05-14 09:07:33'),
(29, 2, '2024-05-13', 'Debit', 'BOI', 1136, 'Amazon currier', 'Clothes', 0, NULL, '2024-05-14 09:08:46'),
(30, 2, '2024-05-18', 'Debit', 'BOI', 950, 'Jeans', 'Other', 0, NULL, '2024-05-18 09:12:24'),
(31, 2, '2024-05-23', 'Debit', 'BOI', 25, 'Dabeli', 'Food', 0, NULL, '2024-05-23 14:26:36'),
(32, 2, '2024-05-25', 'Debit', 'BOI', 300, 'Dr. Mohit', 'Medical', 0, NULL, '2024-05-26 01:18:22'),
(33, 2, '2024-05-25', 'Debit', 'BOI', 900, 'X-ray', 'Medical', 0, NULL, '2024-05-26 01:19:06'),
(34, 2, '2024-05-25', 'Debit', 'BOI', 1411, 'Medicine', 'Medical', 0, NULL, '2024-05-26 01:20:51'),
(35, 2, '2024-05-25', 'Debit', 'BOI', 100, 'Aamba buy', 'Food', 0, NULL, '2024-05-26 01:21:24'),
(36, 2, '2023-12-07', 'Debit', 'BOI', 2000, 'Nitin gf birthday', 'Other', 1, 'Nitin Zade', '2024-05-26 06:45:50'),
(37, 2, '2024-05-26', 'Debit', 'Wallet', 30, 'Bike repair', 'Other', 0, NULL, '2024-05-26 08:20:46'),
(38, 2, '2024-05-26', 'Debit', 'Wallet', 110, 'Petrol 1.02lt', 'Petrol', 0, NULL, '2024-05-26 08:21:10'),
(39, 2, '2024-05-26', 'Debit', 'Wallet', 60, 'Kulfi', 'Other', 0, NULL, '2024-05-26 15:34:16'),
(40, 2, '2024-05-01', 'Credit', 'Wallet', 890, 'Balance', 'Bank', 0, NULL, '2024-05-27 04:15:48'),
(41, 2, '2024-05-27', 'Debit', 'BOI', 50, 'Grocery', 'Glossary', 0, NULL, '2024-05-27 14:52:09'),
(42, 2, '2024-05-29', 'Debit', 'BOI', 721, 'Vi recharge', 'Recharge', 0, NULL, '2024-05-29 03:04:44'),
(43, 2, '2024-05-30', 'Debit', 'BOI', 50, 'Recharge', 'Other', 1, 'Shubham Bawankule', '2024-05-31 03:45:43'),
(44, 2, '2024-06-01', 'Debit', 'BOI', 100, 'Dr. Mohit fees', 'Medical', 0, NULL, '2024-06-01 12:09:35'),
(45, 2, '2024-06-01', 'Debit', 'BOI', 941, 'Medicine', 'Medical', 0, NULL, '2024-06-01 12:09:53'),
(46, 2, '2024-06-01', 'Debit', 'BOI', 50, 'Pineapple juice', 'Food', 0, NULL, '2024-06-01 12:10:10'),
(47, 2, '2024-06-01', 'Debit', 'BOI', 140, 'Rangoli icecream', 'Food', 0, NULL, '2024-06-01 14:26:19'),
(48, 2, '2024-06-02', 'Debit', 'BOI', 5000, 'MRI', 'Medical', 0, NULL, '2024-06-02 17:23:55'),
(49, 2, '2024-06-02', 'Debit', 'BOI', 450, 'Petrol 4.33lt', 'Petrol', 0, NULL, '2024-06-02 17:24:22'),
(50, 2, '2024-06-03', 'Debit', 'BOI', 50, 'Shewpuri', 'Food', 0, NULL, '2024-06-04 01:12:18'),
(51, 2, '2024-06-04', 'Debit', 'Kotal 811', 10000, 'To BOI', 'Bank', 0, NULL, '2024-06-04 01:15:44'),
(52, 2, '2024-06-04', 'Credit', 'BOI', 10000, 'From Kotal811', 'Bank', 0, NULL, '2024-06-04 01:16:08'),
(53, 2, '2024-06-04', 'Debit', 'BOI', 100, 'Dr. Saket Mundhada', 'Medical', 0, NULL, '2024-06-04 14:11:24'),
(54, 2, '2024-06-05', 'Debit', 'BOI', 140, 'Egg curry', 'Food', 0, NULL, '2024-06-05 17:00:33'),
(55, 2, '2024-06-07', 'Debit', 'BOI', 210, 'Egg thali', 'Food', 0, NULL, '2024-06-07 15:34:49'),
(56, 2, '2024-06-08', 'Debit', 'BOI', 460, 'Beer', 'Other', 0, NULL, '2024-06-09 06:36:38'),
(57, 2, '2024-06-08', 'Debit', 'BOI', 1200, 'Hotel White House', 'Other', 0, NULL, '2024-06-09 06:37:05'),
(58, 2, '2024-06-09', 'Debit', 'BOI', 125, 'Biryani', 'Food', 0, NULL, '2024-06-09 08:52:21'),
(59, 2, '2024-06-09', 'Debit', 'BOI', 200, 'Boiler kombdi', 'Food', 0, NULL, '2024-06-09 12:18:32'),
(60, 2, '2024-06-10', 'Debit', 'Wallet', 28, 'Maggie 2', 'Food', 0, NULL, '2024-06-10 08:24:04'),
(61, 2, '2024-06-10', 'Debit', 'BOI', 30, 'Kanda Poha', 'Food', 0, NULL, '2024-06-10 08:24:18'),
(62, 2, '2024-06-10', 'Debit', 'BOI', 420, 'Petrol 4.04lt 28619', 'Petrol', 0, NULL, '2024-06-10 14:11:26'),
(63, 2, '2024-06-10', 'Debit', 'Wallet', 20, 'Dabeli', 'Food', 0, NULL, '2024-06-10 14:11:42'),
(64, 2, '2024-06-10', 'Credit', 'Kotal 811', 21466, 'May24 Payment', 'Salary', 0, NULL, '2024-06-10 14:50:28'),
(65, 2, '2024-06-11', 'Debit', 'BOI', 1900, 'June room rent', 'Other', 0, NULL, '2024-06-12 04:16:24'),
(66, 2, '2024-06-12', 'Debit', 'BOI', 2883, 'Medicine', 'Medical', 0, NULL, '2024-06-12 14:25:06'),
(67, 2, '2024-06-12', 'Credit', 'BOI', 2000, 'From megha tai', 'Other', 1, 'Megha Narad', '2024-06-12 14:25:46'),
(68, 2, '2024-06-12', 'Credit', 'BOI', 200, 'From megha tai', 'Other', 0, NULL, '2024-06-12 14:26:45'),
(69, 2, '2024-06-15', 'Debit', 'BOI', 40, 'Dosa', 'Food', 0, NULL, '2024-06-16 02:58:47'),
(70, 2, '2024-06-15', 'Debit', 'Wallet', 70, 'Ngp to plo', 'Traveling', 0, NULL, '2024-06-16 02:59:57'),
(71, 2, '2024-06-14', 'Debit', 'Wallet', 50, 'To Sameer', 'Other', 0, NULL, '2024-06-16 03:01:07'),
(72, 2, '2024-06-17', 'Debit', 'Wallet', 45, 'Plo to wr', 'Traveling', 0, NULL, '2024-06-17 03:18:16'),
(73, 2, '2024-06-17', 'Debit', 'Wallet', 865, 'Sevagram hospital', 'Medical', 0, NULL, '2024-06-17 06:21:23'),
(74, 2, '2024-06-18', 'Debit', 'Wallet', 80, 'WR to  NGP', 'Traveling', 0, NULL, '2024-06-18 18:26:20'),
(75, 2, '2024-06-17', 'Credit', 'Wallet', 1000, 'Withdraw', 'Bank', 0, NULL, '2024-06-18 18:27:48'),
(76, 2, '2024-06-20', 'Debit', 'BOI', 420, 'Petrol 4.04lt 28823', 'Petrol', 0, NULL, '2024-06-20 14:10:58'),
(77, 2, '2024-06-21', 'Debit', 'Wallet', 20, 'Dabeli', 'Food', 0, NULL, '2024-06-22 03:13:53'),
(78, 2, '2024-06-23', 'Debit', 'BOI', 225, 'Tandoori chicken', 'Food', 0, NULL, '2024-06-24 02:32:48'),
(79, 2, '2024-06-27', 'Debit', 'Wallet', 60, 'Dabeli', 'Food', 0, NULL, '2024-06-29 14:40:57'),
(80, 2, '2024-06-28', 'Debit', 'BOI', 70, 'Apple', 'Food', 0, NULL, '2024-06-29 14:41:19'),
(81, 2, '2024-06-29', 'Debit', 'BOI', 420, 'Petrol 4.04lt 29050', 'Petrol', 0, NULL, '2024-06-29 14:42:35'),
(82, 2, '2024-06-30', 'Debit', 'BOI', 1340, 'Beer', 'Food', 0, NULL, '2024-06-30 10:45:10'),
(83, 2, '2024-06-30', 'Debit', 'Wallet', 210, 'Egg thali', 'Food', 0, NULL, '2024-07-02 03:44:19'),
(84, 2, '2024-06-28', 'Debit', 'BOI', 70, 'Rangoli icecream', 'Food', 0, NULL, '2024-07-02 03:46:03'),
(85, 2, '2024-07-02', 'Debit', 'Kotal 811', 15000, 'BOI transfer', 'Bank', 0, NULL, '2024-07-02 03:51:48'),
(86, 2, '2024-07-02', 'Credit', 'BOI', 15000, 'Kotak trasfer', 'Bank', 0, NULL, '2024-07-02 03:52:15'),
(87, 2, '2024-07-03', 'Debit', 'BOI', 4000, 'ATM Withdraw', 'Bank', 0, NULL, '2024-07-03 06:25:40'),
(88, 2, '2024-07-03', 'Credit', 'Wallet', 4000, 'ATM Withdraw', 'Bank', 0, NULL, '2024-07-03 06:26:05'),
(89, 2, '2024-07-03', 'Debit', 'Wallet', 80, 'Maggie icecream', 'Food', 0, NULL, '2024-07-03 06:26:35'),
(90, 2, '2024-07-03', 'Debit', 'Wallet', 3650, 'Jully24 rent', 'Other', 0, NULL, '2024-07-03 06:27:12'),
(91, 2, '2024-07-03', 'Credit', 'BOI', 1750, 'From sameer rent', 'Bank', 0, NULL, '2024-07-03 06:27:45'),
(92, 2, '2024-07-04', 'Debit', 'BOI', 2600, 'Mess 1Jully 24', 'Food', 0, NULL, '2024-07-04 04:34:29'),
(93, 2, '2024-07-04', 'Debit', 'BOI', 20, 'Airtel Talktime', 'Recharge', 0, NULL, '2024-07-04 04:35:25'),
(94, 2, '2024-05-26', 'Debit', 'BOI', 2300, 'Mess 20may24', 'Food', 0, NULL, '2024-07-04 04:43:26'),
(95, 2, '2024-07-06', 'Debit', 'Wallet', 30, 'Dabeli', 'Food', 0, NULL, '2024-07-07 02:48:57'),
(96, 2, '2024-07-06', 'Debit', 'Wallet', 75, 'Ajni to plo', 'Traveling', 0, NULL, '2024-07-07 02:49:20'),
(97, 2, '2024-07-08', 'Debit', 'Wallet', 105, 'Plo to ajni', 'Traveling', 0, NULL, '2024-07-08 04:29:18'),
(98, 2, '2024-07-08', 'Debit', 'BOI', 420, 'Petrol 4.04lt 29278', 'Petrol', 0, NULL, '2024-07-08 09:25:02'),
(99, 2, '2024-07-08', 'Debit', 'Wallet', 5, 'Air', 'Petrol', 0, NULL, '2024-07-08 09:26:36'),
(100, 2, '2024-07-08', 'Debit', 'BOI', 2000, 'Megha tai saree', 'Bank', 0, NULL, '2024-07-10 03:52:32'),
(101, 2, '2024-07-10', 'Credit', 'Kotal 811', 23967, 'June24 payment', 'Salary', 0, NULL, '2024-07-11 03:46:58'),
(102, 2, '2024-07-13', 'Debit', 'Wallet', 20, 'Dabeli', 'Food', 0, NULL, '2024-07-14 05:16:55'),
(103, 2, '2024-07-14', 'Debit', 'BOI', 500, 'D-mart glossary', 'Glossary', 0, NULL, '2024-07-14 09:07:43'),
(104, 2, '2024-07-14', 'Debit', 'BOI', 521, 'D-mart', 'Food', 0, NULL, '2024-07-14 09:08:30'),
(105, 2, '2024-07-14', 'Debit', 'BOI', 160, 'Veg thali', 'Food', 0, NULL, '2024-07-14 09:43:49'),
(106, 2, '2024-07-14', 'Debit', 'BOI', 250, 'Underwear', 'Clothes', 0, NULL, '2024-07-14 14:54:18'),
(107, 2, '2024-07-14', 'Debit', 'Wallet', 48, '6 poli', 'Food', 0, NULL, '2024-07-14 14:59:21'),
(108, 2, '2024-07-14', 'Debit', 'Wallet', 21, '3 eggs', 'Food', 0, NULL, '2024-07-15 03:09:52'),
(109, 2, '2024-07-15', 'Debit', 'BOI', 100, 'Tikhat mith dabba', 'Other', 0, NULL, '2024-07-15 07:04:41'),
(110, 2, '2024-07-15', 'Debit', 'BOI', 170, 'Veg thali', 'Food', 0, NULL, '2024-07-16 04:13:02'),
(111, 2, '2024-07-16', 'Debit', 'BOI', 420, 'Petrol 4.04lt 29502', 'Petrol', 0, NULL, '2024-07-16 17:21:16'),
(112, 2, '2024-07-16', 'Debit', 'BOI', 170, 'Veg thali', 'Food', 0, NULL, '2024-07-16 18:04:08'),
(113, 2, '2024-07-20', 'Debit', 'Wallet', 60, 'Ajni to plo', 'Traveling', 0, NULL, '2024-07-23 06:21:35'),
(114, 2, '2024-07-22', 'Debit', 'Wallet', 95, 'Plo to ajni', 'Traveling', 0, NULL, '2024-07-23 06:22:01'),
(115, 2, '2024-07-25', 'Debit', 'Kotal 811', 10000, 'For lic deposit', 'Bank', 0, NULL, '2024-07-25 02:41:21'),
(116, 2, '2024-07-25', 'Credit', 'SBI', 21400, 'Balance', 'Bank', 0, NULL, '2024-07-25 02:42:06'),
(117, 2, '2024-07-26', 'Credit', 'Wallet', 950, 'From Baba', 'Bank', 0, NULL, '2024-07-26 08:13:52'),
(118, 2, '2024-07-26', 'Debit', 'Wallet', 420, 'Petrol 4.04lt 29732', 'Petrol', 0, NULL, '2024-07-26 08:15:18'),
(119, 2, '2024-07-27', 'Debit', 'Wallet', 50, 'Pakode', 'Food', 0, NULL, '2024-07-28 03:42:10'),
(120, 2, '2024-07-27', 'Debit', 'BOI', 883, 'Orange City Hospital', 'Medical', 0, NULL, '2024-07-28 03:42:46'),
(121, 2, '2024-07-28', 'Debit', 'BOI', 160, 'Veg thali', 'Food', 0, NULL, '2024-07-28 14:51:26'),
(122, 2, '2024-07-29', 'Debit', 'BOI', 62, 'Dettol liquid', 'Other', 0, NULL, '2024-08-01 04:02:45'),
(123, 2, '2024-07-30', 'Debit', 'BOI', 50, 'Dabeli with yash', 'Food', 0, NULL, '2024-08-01 04:03:12'),
(124, 2, '2024-08-02', 'Debit', 'BOI', 3300, 'Aug24 Rent', 'Other', 0, NULL, '2024-08-02 06:38:00'),
(125, 2, '2024-08-11', 'Debit', 'BOI', 70, 'Rangoli ice-cream', 'Food', 0, NULL, '2024-08-14 07:15:09'),
(126, 2, '2024-08-11', 'Debit', 'BOI', 154, 'veg thali', 'Food', 0, NULL, '2024-08-14 07:15:36'),
(127, 2, '2024-08-08', 'Debit', 'BOI', 1000, 'for cylinder buy', 'Other', 1, 'Yash Linganwar', '2024-08-14 07:16:34'),
(128, 2, '2024-08-07', 'Debit', 'BOI', 38, 'maggie', 'Food', 0, NULL, '2024-08-14 07:17:59'),
(129, 2, '2024-08-07', 'Debit', 'BOI', 2600, 'Mess from 7Aug', 'Food', 0, NULL, '2024-08-14 07:18:40'),
(130, 2, '2024-08-07', 'Credit', 'BOI', 15000, 'from kotak', 'Bank', 0, NULL, '2024-08-14 07:20:42'),
(131, 2, '2024-08-07', 'Debit', 'Kotal 811', 15000, 'to BOI', 'Bank', 0, NULL, '2024-08-14 07:21:03'),
(132, 2, '2024-08-10', 'Credit', 'Kotal 811', 29652, 'Jully24 Salary', 'Salary', 0, NULL, '2024-08-14 07:21:43'),
(133, 2, '2024-08-05', 'Debit', 'BOI', 420, 'Petrol 4.04lt 29015', 'Petrol', 0, NULL, '2024-08-14 08:00:28'),
(134, 2, '2024-08-14', 'Debit', 'BOI', 420, 'Petrol 4.04lt 29284', 'Petrol', 0, NULL, '2024-08-14 08:01:06'),
(135, 2, '2024-08-14', 'Debit', 'BOI', 1162, 'Casualty & Medicine', 'Medical', 1, 'Vividha Gajbhiye', '2024-08-14 17:29:52'),
(136, 2, '2024-08-15', 'Credit', 'BOI', 1162, 'From Vividha', 'Medical', 1, 'Vividha Gajbhiye', '2024-08-15 09:59:43'),
(137, 2, '2024-08-17', 'Debit', 'Kotal 811', 50000, 'To BOI', 'Bank', 0, NULL, '2024-08-17 12:45:30'),
(138, 2, '2024-08-17', 'Credit', 'BOI', 50000, 'From Kotak', 'Bank', 0, NULL, '2024-08-17 12:45:58'),
(139, 2, '2024-08-18', 'Debit', 'Wallet', 100, 'Nikhil bike', 'Petrol', 0, NULL, '2024-08-18 07:39:26'),
(140, 2, '2024-08-18', 'Debit', 'BOI', 250, '10 Gajre', 'Other', 0, NULL, '2024-08-18 07:39:44'),
(141, 2, '2024-08-18', 'Debit', 'BOI', 1500, 'Baby Shower Photo', 'Other', 0, NULL, '2024-08-18 21:03:49'),
(142, 2, '2024-08-19', 'Debit', 'BOI', 100, '10 gadi', 'Other', 0, NULL, '2024-08-19 07:45:06'),
(143, 2, '2024-08-19', 'Debit', 'BOI', 90, '3 camphor', 'Other', 0, NULL, '2024-08-19 07:45:29'),
(144, 2, '2024-08-20', 'Debit', 'Wallet', 160, 'Plo to ajni', 'Other', 0, NULL, '2024-08-20 04:11:01'),
(145, 2, '2024-08-20', 'Debit', 'BOI', 45, 'Dosa', 'Food', 0, NULL, '2024-08-20 04:11:21'),
(146, 2, '2024-08-20', 'Debit', 'BOI', 160, '2 puncher', 'Other', 0, NULL, '2024-08-20 04:11:38'),
(147, 2, '2024-08-24', 'Debit', 'BOI', 420, 'Petrol 4.04lt 30391', 'Petrol', 0, NULL, '2024-08-24 04:18:33'),
(148, 2, '2024-08-29', 'Debit', 'BOI', 1000, 'For cylinder', 'Bank', 1, 'Kailas narad', '2024-08-29 14:03:47'),
(149, 2, '2024-08-30', 'Debit', 'BOI', 420, 'Petrol 4.04 lt 30618', 'Petrol', 0, NULL, '2024-08-30 08:42:18'),
(150, 2, '2024-09-01', 'Debit', 'BOI', 3500, 'Withdraw', 'Bank', 0, NULL, '2024-09-01 15:12:17'),
(151, 2, '2024-09-01', 'Credit', 'Wallet', 3500, 'Withdraw from BOI', 'Bank', 0, NULL, '2024-09-01 15:12:37'),
(152, 2, '2024-09-01', 'Debit', 'Wallet', 3370, 'Room Rent Sep24', 'Other', 0, NULL, '2024-09-01 15:13:16'),
(153, 2, '2024-09-01', 'Debit', 'Wallet', 160, 'Veg thali', 'Food', 0, NULL, '2024-09-01 15:13:39'),
(154, 2, '2024-08-31', 'Debit', 'Wallet', 85, 'Jam sawali trip', 'Other', 0, NULL, '2024-09-01 15:15:56'),
(155, 2, '2024-09-03', 'Debit', 'BOI', 2600, 'Mess 7 sep', 'Food', 0, NULL, '2024-09-03 10:40:16'),
(156, 2, '2024-09-04', 'Debit', 'BOI', 100, 'Yash shadi country', 'Other', 0, NULL, '2024-09-05 04:05:52'),
(157, 2, '2024-09-06', 'Debit', 'BOI', 150, 'Helmet Lock', 'Other', 0, NULL, '2024-09-06 05:01:38'),
(158, 2, '2024-09-06', 'Debit', 'Wallet', 75, 'Ajni to plo', 'Traveling', 0, NULL, '2024-09-09 08:07:04'),
(159, 2, '2024-09-07', 'Debit', 'BOI', 200, 'Cutting', 'Other', 0, NULL, '2024-09-09 08:07:37'),
(160, 2, '2024-09-07', 'Debit', 'BOI', 210, 'Petrol duet', 'Other', 0, NULL, '2024-09-09 08:08:02'),
(161, 2, '2024-09-07', 'Debit', 'BOI', 1000, 'Withdraw', 'Bank', 0, NULL, '2024-09-09 08:08:29'),
(162, 2, '2024-09-07', 'Credit', 'Wallet', 1000, 'Withdraw BOI', 'Bank', 0, NULL, '2024-09-09 08:08:51'),
(163, 2, '2024-09-07', 'Debit', 'Wallet', 500, 'Lower clothes', 'Other', 0, NULL, '2024-09-09 08:09:11'),
(164, 2, '2024-09-07', 'Debit', 'Wallet', 70, 'Sambar masala', 'Food', 0, NULL, '2024-09-09 08:09:34'),
(165, 2, '2024-09-07', 'Credit', 'Wallet', 500, 'From dada', 'Other', 0, NULL, '2024-09-09 08:09:51'),
(166, 2, '2024-09-10', 'Credit', 'Kotal 811', 27333, 'Aug24 salary', 'Salary', 0, NULL, '2024-09-11 03:04:33'),
(167, 2, '2024-09-11', 'Debit', 'Kotal 811', 310, 'Petrol 3.00lt 30828', 'Petrol', 0, NULL, '2024-09-11 05:01:04'),
(168, 2, '2024-09-11', 'Debit', 'Kotal 811', 260, 'Kaju katli', 'Food', 0, NULL, '2024-09-11 05:20:56'),
(169, 2, '2024-09-12', 'Debit', 'BOI', 20, 'Tire repair', 'Petrol', 0, NULL, '2024-09-12 08:53:05'),
(170, 2, '2024-09-15', 'Debit', 'Wallet', 250, 'Ngp to plo BUS', 'Traveling', 0, NULL, '2024-09-16 02:27:32'),
(171, 2, '2024-09-15', 'Debit', 'Kotal 811', 420, 'Petrol 4.04lt 30982', 'Petrol', 0, NULL, '2024-09-16 02:29:21'),
(172, 2, '2024-09-16', 'Debit', 'Wallet', 30, 'Gupchup', 'Food', 0, NULL, '2024-09-17 06:47:13'),
(173, 2, '2024-09-16', 'Debit', 'Kotal 811', 80, 'Manchurian', 'Food', 0, NULL, '2024-09-17 06:47:31'),
(174, 2, '2024-09-17', 'Credit', 'Kotal 811', 1000, 'From yash', 'Other', 1, 'Yash Linganwar', '2024-09-17 06:50:14'),
(175, 2, '2024-09-17', 'Credit', 'Kotal 811', 2500, 'From megha tai', 'Bank', 0, NULL, '2024-09-17 06:51:27'),
(176, 2, '2024-09-17', 'Debit', 'Kotal 811', 2500, 'Withdraw', 'Bank', 0, NULL, '2024-09-17 06:55:17'),
(177, 2, '2024-09-17', 'Debit', 'Wallet', 130, 'Rasmalai', 'Food', 0, NULL, '2024-09-17 08:10:54'),
(178, 2, '2024-09-18', 'Debit', 'Wallet', 125, 'Plo to ajni', 'Traveling', 0, NULL, '2024-09-18 04:20:14'),
(179, 2, '2024-09-18', 'Debit', 'Kotal 811', 45, 'Dosa', 'Food', 0, NULL, '2024-09-18 04:20:31'),
(180, 2, '2024-09-18', 'Debit', 'Kotal 811', 195, 'Veg thali + paneer', 'Food', 0, NULL, '2024-09-19 03:43:47'),
(181, 2, '2024-09-19', 'Debit', 'Kotal 811', 170, 'Veg thali', 'Food', 0, NULL, '2024-09-19 07:13:47'),
(182, 2, '2024-09-19', 'Debit', 'Kotal 811', 170, 'Veg thali 2', 'Food', 0, NULL, '2024-09-20 12:52:21'),
(183, 2, '2024-09-21', 'Debit', 'Kotal 811', 65, 'Falal', 'Food', 0, NULL, '2024-09-22 01:10:01'),
(184, 2, '2024-09-21', 'Debit', 'Wallet', 20, 'Dabeli', 'Food', 0, NULL, '2024-09-22 01:10:20'),
(185, 2, '2024-09-22', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt 31203', 'Petrol', 0, NULL, '2024-09-23 08:57:56'),
(186, 2, '2024-09-22', 'Debit', 'Kotal 811', 160, 'Special Biryani', 'Food', 0, NULL, '2024-09-23 08:58:21'),
(187, 2, '2024-09-22', 'Debit', 'Kotal 811', 190, 'Cold drinks', 'Food', 0, NULL, '2024-09-23 08:58:50'),
(188, 2, '2024-09-22', 'Debit', 'BOI', 22, 'Vividha recharge', 'Other', 0, NULL, '2024-09-23 08:59:08'),
(189, 2, '2024-09-24', 'Debit', 'Kotal 811', 64, 'Maggie pohe', 'Food', 0, NULL, '2024-09-24 08:32:53'),
(190, 2, '2024-09-24', 'Credit', 'Kotal 811', 100, 'Yash petrol', 'Other', 0, NULL, '2024-09-24 08:33:20'),
(191, 2, '2024-09-29', 'Debit', 'Kotal 811', 1010, 'Reliance Mart', 'Glossary', 0, NULL, '2024-09-29 07:09:23'),
(192, 2, '2024-09-29', 'Debit', 'Kotal 811', 180, 'Hand Watch', 'Other', 0, NULL, '2024-09-30 05:36:14'),
(193, 2, '2024-09-29', 'Debit', 'BOI', 55, 'Manchurian rice', 'Food', 0, NULL, '2024-09-30 05:36:34'),
(194, 2, '2024-09-29', 'Debit', 'Kotal 811', 110, 'Transaction failed', 'Food', 0, NULL, '2024-09-30 05:37:12'),
(195, 2, '2024-10-01', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt 31425', 'Petrol', 0, NULL, '2024-10-01 11:01:11'),
(196, 2, '2024-10-01', 'Debit', 'Wallet', 12, 'Chips', 'Other', 0, NULL, '2024-10-02 02:24:06'),
(197, 2, '2024-10-02', 'Debit', 'Kotal 811', 3500, 'Withdraw', 'Bank', 0, NULL, '2024-10-02 04:23:38'),
(198, 2, '2024-10-02', 'Credit', 'Wallet', 3500, 'Kotak withdrawal', 'Bank', 0, NULL, '2024-10-02 04:24:03'),
(199, 2, '2024-10-02', 'Debit', 'Wallet', 3500, 'Rent Oct 24 200Pending', 'Other', 0, NULL, '2024-10-02 04:25:48'),
(200, 2, '2024-10-02', 'Debit', 'Wallet', 35, '½kg kanda', 'Food', 0, NULL, '2024-10-02 12:45:05'),
(201, 2, '2024-10-04', 'Debit', 'Wallet', 30, 'Falal', 'Food', 0, NULL, '2024-10-06 12:18:33'),
(202, 2, '2024-10-05', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt ~31640', 'Petrol', 0, NULL, '2024-10-06 12:19:13'),
(203, 2, '2024-10-06', 'Debit', 'Wallet', 200, 'Mahakali Mandir', 'Food', 0, NULL, '2024-10-06 12:20:10'),
(204, 2, '2024-10-03', 'Credit', 'Kotal 811', 110, 'Transaction Failed Return', 'Food', 0, NULL, '2024-10-06 12:23:06'),
(205, 2, '2024-10-07', 'Debit', 'Kotal 811', 50, 'Dabeli', 'Food', 0, NULL, '2024-10-08 08:07:46'),
(206, 2, '2024-10-08', 'Debit', 'Kotal 811', 40, 'Sambar wada', 'Food', 0, NULL, '2024-10-08 08:08:11'),
(207, 2, '2024-10-08', 'Credit', 'Kotal 811', 30600, 'Sep24 Salary', 'Salary', 0, NULL, '2024-10-08 08:08:36'),
(208, 2, '2024-10-10', 'Debit', 'Wallet', 50, 'Falal fruit', 'Food', 0, NULL, '2024-10-10 15:44:04'),
(209, 2, '2024-10-10', 'Debit', 'Kotal 811', 95, 'Falal shrikhand', 'Food', 0, NULL, '2024-10-10 15:44:26'),
(210, 2, '2024-10-11', 'Debit', 'Kotal 811', 520, 'Petrol 5 lt 31857', 'Petrol', 0, NULL, '2024-10-11 05:05:37'),
(211, 2, '2024-10-12', 'Debit', 'Kotal 811', 90, '2 dosa', 'Food', 0, NULL, '2024-10-12 05:28:48'),
(212, 2, '2024-10-12', 'Credit', 'BOI', 25000, 'From megha tai', 'Bank', 0, NULL, '2024-10-13 03:30:08'),
(213, 2, '2024-10-12', 'Debit', 'Kotal 811', 28000, 'To baba', 'Bank', 0, NULL, '2024-10-13 03:30:31'),
(214, 2, '2024-10-14', 'Debit', 'Kotal 811', 1550, 'Bike tire', 'Petrol', 0, NULL, '2024-10-14 06:40:50'),
(215, 2, '2024-10-14', 'Debit', 'Kotal 811', 420, 'Petrol 4.02 lt 32080', 'Petrol', 0, NULL, '2024-10-14 06:41:17'),
(216, 2, '2024-10-14', 'Debit', 'Kotal 811', 200, 'Withdraw', 'Bank', 0, NULL, '2024-10-14 06:41:37'),
(217, 2, '2024-10-14', 'Credit', 'Wallet', 144, 'Withdraw kotak', 'Bank', 0, NULL, '2024-10-14 06:41:56'),
(218, 2, '2024-10-15', 'Debit', 'Kotal 811', 190, 'Clasburg colddrink', 'Food', 0, NULL, '2024-10-15 17:20:40'),
(219, 2, '2024-10-16', 'Debit', 'Kotal 811', 2600, 'Mess 16 Oct', 'Food', 0, NULL, '2024-10-15 17:22:43'),
(220, 2, '2024-10-19', 'Debit', 'Wallet', 50, 'Falal', 'Food', 0, NULL, '2024-10-20 06:44:34'),
(221, 2, '2024-10-20', 'Debit', 'Kotal 811', 160, 'Veg thali', 'Food', 0, NULL, '2024-10-20 15:59:13'),
(222, 2, '2024-10-22', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt 32301', 'Petrol', 0, NULL, '2024-10-22 06:14:29'),
(223, 2, '2024-10-22', 'Debit', 'Kotal 811', 250, 'Underwear', 'Other', 0, NULL, '2024-10-25 03:45:01'),
(224, 2, '2024-10-22', 'Debit', 'Kotal 811', 82, 'Pohe maggie', 'Food', 0, NULL, '2024-10-25 03:45:21'),
(225, 2, '2024-10-25', 'Debit', 'Kotal 811', 75, 'Dabeli', 'Food', 0, NULL, '2024-10-25 14:29:48'),
(226, 2, '2024-10-26', 'Debit', 'Wallet', 10, 'Falal', 'Food', 0, NULL, '2024-10-26 13:33:22'),
(227, 2, '2024-10-27', 'Debit', 'Kotal 811', 2000, 'Withdraw', 'Bank', 0, NULL, '2024-10-28 14:47:54'),
(228, 2, '2024-10-27', 'Credit', 'Wallet', 2000, 'Withdraw', 'Bank', 0, NULL, '2024-10-28 14:48:10'),
(229, 2, '2024-10-28', 'Debit', 'Wallet', 10, 'Parking Hospital', 'Petrol', 0, NULL, '2024-10-28 14:48:42'),
(230, 2, '2024-10-28', 'Debit', 'Wallet', 100, 'Dabeli office mate', 'Food', 0, NULL, '2024-10-28 14:49:03'),
(231, 2, '2024-10-28', 'Credit', 'Kotal 811', 15000, 'Diwali Bonus', 'Bank', 0, NULL, '2024-10-28 14:49:29'),
(232, 2, '2024-10-30', 'Debit', 'Kotal 811', 4563, 'Hostinger Purchase 24m', 'Other', 0, NULL, '2024-10-30 06:22:46'),
(233, 2, '2024-10-31', 'Debit', 'Kotal 811', 520, 'Petrol 5lt 32691', 'Petrol', 0, NULL, '2024-10-31 14:13:41'),
(234, 2, '2024-10-31', 'Debit', 'Kotal 811', 65, 'KitKat chocolate', 'Food', 0, NULL, '2024-10-31 14:15:01'),
(235, 2, '2024-11-04', 'Debit', 'Kotal 811', 3000, 'To baba', 'Bank', 0, NULL, '2024-11-05 06:13:35'),
(236, 2, '2024-11-04', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt 32915', 'Petrol', 0, NULL, '2024-11-05 06:14:05'),
(237, 2, '2024-11-01', 'Debit', 'Kotal 811', 10, 'Devi odhani', 'Other', 0, NULL, '2024-11-05 06:14:51'),
(238, 2, '2024-11-03', 'Debit', 'Wallet', 105, 'Family use', 'Other', 0, NULL, '2024-11-05 06:18:16'),
(239, 2, '2024-11-03', 'Debit', 'BOI', 250, 'Hair saloon', 'Other', 0, NULL, '2024-11-05 06:19:28'),
(240, 2, '2024-11-05', 'Debit', 'Kotal 811', 3000, 'Withdraw', 'Bank', 0, NULL, '2024-11-05 08:38:42'),
(241, 2, '2024-11-05', 'Debit', 'Kotal 811', 50, 'Salt & Biscuit', 'Food', 0, NULL, '2024-11-05 08:39:21'),
(242, 2, '2024-11-05', 'Credit', 'Wallet', 3000, 'Withdraw kotak', 'Bank', 0, NULL, '2024-11-05 08:39:52'),
(243, 2, '2024-11-05', 'Debit', 'Wallet', 20, 'Dabeli', 'Food', 0, NULL, '2024-11-06 01:49:11'),
(244, 2, '2024-11-05', 'Debit', 'Kotal 811', 150, 'Veg thali', 'Food', 0, NULL, '2024-11-06 01:49:33'),
(245, 2, '2024-11-06', 'Debit', 'Wallet', 3050, 'Rent Nov24', 'Other', 0, NULL, '2024-11-06 04:30:31'),
(246, 2, '2024-11-06', 'Debit', 'Kotal 811', 90, 'Chicken Biryani', 'Food', 0, NULL, '2024-11-07 02:49:48'),
(247, 2, '2024-11-07', 'Debit', 'Kotal 811', 180, 'Veg thali', 'Food', 0, NULL, '2024-11-07 08:18:41'),
(248, 2, '2024-11-08', 'Debit', 'Kotal 811', 90, 'Veg thali', 'Food', 0, NULL, '2024-11-08 08:08:38'),
(249, 2, '2024-11-08', 'Debit', 'Kotal 811', 90, 'Half biryani', 'Food', 0, NULL, '2024-11-08 19:09:18'),
(250, 2, '2024-11-09', 'Debit', 'Kotal 811', 170, 'Veg thali', 'Food', 0, NULL, '2024-11-09 17:36:37'),
(251, 2, '2024-11-10', 'Debit', 'Kotal 811', 520, 'Petrol 5 lt 33125', 'Petrol', 0, NULL, '2024-11-10 03:05:52'),
(252, 2, '2024-11-11', 'Debit', 'Wallet', 19, 'Dahi', 'Food', 0, NULL, '2024-11-11 08:33:42'),
(253, 2, '2024-11-11', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt 33375', 'Petrol', 0, NULL, '2024-11-11 08:34:42'),
(254, 2, '2024-11-11', 'Debit', 'Wallet', 30, 'Dabeli', 'Food', 0, NULL, '2024-11-11 14:38:04'),
(255, 2, '2024-11-11', 'Credit', 'Kotal 811', 32800, 'Oct24 Salary', 'Salary', 0, NULL, '2024-11-11 14:38:54'),
(256, 2, '2024-11-11', 'Debit', 'Kotal 811', 150, 'Veg thali', 'Food', 0, NULL, '2024-11-11 17:42:00'),
(257, 2, '2024-11-12', 'Debit', 'Kotal 811', 30000, 'To BOI', 'Bank', 0, NULL, '2024-11-12 03:59:35'),
(258, 2, '2024-11-12', 'Credit', 'BOI', 30000, 'From Kotak', 'Bank', 0, NULL, '2024-11-12 04:00:04'),
(259, 2, '2024-11-03', 'Debit', 'Wallet', 1000, 'To sister', 'Other', 0, NULL, '2024-11-12 04:00:55'),
(260, 2, '2024-11-13', 'Debit', 'Kotal 811', 859, 'Vi recharge', 'Recharge', 0, NULL, '2024-11-13 04:43:53'),
(261, 2, '2024-11-13', 'Debit', 'Kotal 811', 250, 'Cutting', 'Other', 0, NULL, '2024-11-13 04:44:26'),
(262, 2, '2024-11-16', 'Debit', 'Wallet', 40, 'Donuts', 'Food', 0, NULL, '2024-11-17 02:13:48'),
(263, 2, '2024-11-17', 'Debit', 'BOI', 100, 'To megha tai', 'Bank', 0, NULL, '2024-11-17 10:54:18'),
(264, 2, '2024-11-17', 'Debit', 'BOI', 18, 'Bank sms charges', 'Other', 0, NULL, '2024-11-17 10:55:11'),
(265, 2, '2024-11-17', 'Debit', 'Kotal 811', 265, 'Boiler chicken', 'Food', 0, NULL, '2024-11-17 12:25:39'),
(266, 2, '2024-11-17', 'Debit', 'Wallet', 10, 'Kadha masala', 'Food', 0, NULL, '2024-11-17 12:45:17'),
(267, 2, '2024-11-19', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt 33578', 'Petrol', 0, NULL, '2024-11-19 13:57:16'),
(268, 2, '2024-11-24', 'Debit', 'Kotal 811', 703, 'RMart With foods', 'Glossary', 0, NULL, '2024-11-24 13:16:43'),
(269, 2, '2024-11-24', 'Debit', 'Kotal 811', 220, 'Tandoori chicken', 'Food', 0, NULL, '2024-11-24 16:48:24'),
(270, 2, '2024-11-24', 'Debit', 'Kotal 811', 500, 'to Kailash narad', 'Bank', 1, 'Kailas narad', '2024-11-24 16:49:03'),
(271, 2, '2024-11-28', 'Debit', 'Kotal 811', 220, 'Petrol 2.12 lt 33781', 'Petrol', 0, NULL, '2024-11-29 14:57:52'),
(272, 2, '2024-11-30', 'Debit', 'Kotal 811', 3000, 'Withdraw', 'Bank', 0, NULL, '2024-11-30 06:06:29'),
(273, 2, '2024-11-30', 'Credit', 'Wallet', 3000, 'From Kotak', 'Bank', 0, NULL, '2024-11-30 06:06:52'),
(274, 2, '2024-11-30', 'Debit', 'Wallet', 30, 'Cold Drink', 'Food', 0, NULL, '2024-11-30 17:26:34'),
(275, 2, '2024-12-01', 'Debit', 'Wallet', 3250, 'Rent Dec24', 'Other', 0, NULL, '2024-12-01 05:13:18'),
(276, 2, '2024-12-01', 'Debit', 'Kotal 811', 2800, 'Mess 1Dec', 'Food', 0, NULL, '2024-12-01 05:13:42'),
(277, 2, '2024-12-01', 'Debit', 'Kotal 811', 3293, 'Dmart shoping', 'Glossary', 0, NULL, '2024-12-01 09:39:29'),
(278, 2, '2024-12-01', 'Debit', 'Kotal 811', 100, 'Hand gloves', 'Clothes', 0, NULL, '2024-12-01 13:07:07'),
(279, 2, '2024-12-01', 'Debit', 'Kotal 811', 700, 'Matan 1kg', 'Food', 0, NULL, '2024-12-01 13:07:31'),
(280, 2, '2024-12-01', 'Credit', 'Wallet', 700, 'Matan 1kg return', 'Food', 0, NULL, '2024-12-04 04:27:57'),
(281, 2, '2024-12-01', 'Credit', 'Wallet', 1000, 'Dmart return', 'Glossary', 0, NULL, '2024-12-04 04:28:27'),
(282, 2, '2024-12-01', 'Debit', 'Kotal 811', 210, 'Petrol 2.02 lt 33889', 'Petrol', 0, NULL, '2024-12-04 04:35:31'),
(283, 2, '2024-12-05', 'Debit', 'Kotal 811', 110, 'Petrol 1 lt 33990', 'Petrol', 0, NULL, '2024-12-05 13:20:13'),
(284, 2, '2024-12-05', 'Debit', 'Kotal 811', 60, 'Tea triet', 'Food', 0, NULL, '2024-12-06 02:58:05'),
(285, 2, '2024-12-07', 'Debit', 'Kotal 811', 110, 'Petrol 1 lt 34060', 'Petrol', 0, NULL, '2024-12-07 05:12:29'),
(286, 2, '2024-12-07', 'Debit', 'Kotal 811', 75, 'Rangoli icecream', 'Food', 0, NULL, '2024-12-07 15:49:21'),
(287, 2, '2024-12-08', 'Debit', 'Wallet', 175, 'Ngp to plo bus', 'Traveling', 0, NULL, '2024-12-08 09:31:23'),
(288, 2, '2024-12-08', 'Debit', 'Kotal 811', 5000, 'To Rupesh', 'Bank', 1, 'Rupesh Suryawanshi', '2024-12-08 10:38:09'),
(289, 2, '2024-12-08', 'Credit', 'Wallet', 500, 'From kailash narad', 'Bank', 1, 'Kailas narad', '2024-12-08 12:49:09'),
(290, 2, '2024-12-08', 'Debit', 'Wallet', 25, 'Badam shake', 'Food', 0, NULL, '2024-12-08 15:48:03'),
(291, 2, '2024-12-08', 'Debit', 'Wallet', 20, 'Tharmacol bins', 'Other', 0, NULL, '2024-12-08 15:48:40'),
(292, 2, '2024-12-08', 'Debit', 'Kotal 811', 1700, 'Kailas dress', 'Clothes', 0, NULL, '2024-12-08 15:49:06'),
(293, 2, '2024-12-09', 'Debit', 'Wallet', 20, 'Tire pressure', 'Petrol', 0, NULL, '2024-12-09 04:50:48'),
(294, 2, '2024-12-09', 'Credit', 'Kotal 811', 4000, 'From rupesh', 'Bank', 1, 'Rupesh Suryawanshi', '2024-12-09 07:13:45'),
(295, 2, '2024-12-09', 'Credit', 'Kotal 811', 1700, 'Clothes refund', 'Clothes', 0, NULL, '2024-12-09 07:16:45'),
(296, 2, '2024-12-09', 'Debit', 'Wallet', 75, 'Small balloon', 'Other', 0, NULL, '2024-12-09 08:11:21'),
(297, 2, '2024-12-09', 'Debit', 'Wallet', 210, 'Duet petrol', 'Petrol', 0, NULL, '2024-12-09 13:33:52'),
(298, 2, '2024-12-10', 'Debit', 'Wallet', 300, '10 gadda', 'Other', 0, NULL, '2024-12-10 13:29:33'),
(299, 2, '2024-12-10', 'Debit', 'Wallet', 70, 'Kadki bhaje', 'Food', 0, NULL, '2024-12-10 13:29:53'),
(300, 2, '2024-12-10', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt 34110', 'Petrol', 0, NULL, '2024-12-11 01:01:44'),
(301, 2, '2024-12-10', 'Debit', 'Kotal 811', 810, 'Bike servicing', 'Petrol', 0, NULL, '2024-12-11 01:03:40'),
(302, 2, '2024-12-10', 'Debit', 'Wallet', 1086, 'Missing entry', 'Other', 0, NULL, '2024-12-11 08:15:26'),
(303, 2, '2024-12-11', 'Debit', 'Kotal 811', 324, 'SMS ATM charges', 'Bank', 0, NULL, '2024-12-11 08:19:13'),
(304, 2, '2024-12-11', 'Debit', 'Kotal 811', 250, 'Underwear Baniyaan', 'Clothes', 0, NULL, '2024-12-11 09:30:12'),
(305, 2, '2024-12-14', 'Debit', 'Wallet', 20, 'Falal', 'Food', 0, NULL, '2024-12-14 08:52:44'),
(306, 2, '2024-12-14', 'Credit', 'Kotal 811', 32250, 'Salary Nov24', 'Salary', 0, NULL, '2024-12-14 08:53:13'),
(307, 2, '2024-12-14', 'Credit', 'Kotal 811', 1000, 'From rupesh', 'Bank', 1, 'Rupesh Suryawanshi', '2024-12-14 08:57:57'),
(308, 2, '2024-12-15', 'Debit', 'Kotal 811', 60, 'Dahi Gupchup', 'Food', 0, NULL, '2024-12-15 13:23:58'),
(309, 2, '2024-12-15', 'Debit', 'Kotal 811', 60, 'Manchurian Rice', 'Food', 0, NULL, '2024-12-15 13:41:32'),
(310, 2, '2024-12-19', 'Debit', 'Wallet', 30, 'Dabeli', 'Food', 0, NULL, '2024-12-19 16:16:32'),
(311, 2, '2024-12-19', 'Credit', 'Kotal 811', 1100, 'From megha tai', 'Bank', 1, 'Kailas narad', '2024-12-19 16:17:20'),
(312, 2, '2024-12-20', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt 34313', 'Petrol', 0, NULL, '2024-12-19 16:17:56'),
(313, 2, '2024-12-21', 'Debit', 'Wallet', 20, 'Falal', 'Food', 0, NULL, '2024-12-23 04:32:05'),
(314, 2, '2024-12-22', 'Debit', 'Kotal 811', 160, 'Veg thali', 'Food', 0, NULL, '2024-12-23 04:32:25'),
(315, 2, '2024-12-22', 'Debit', 'Kotal 811', 723, 'D-Mart shopping', 'Glossary', 0, NULL, '2024-12-23 04:32:51'),
(316, 2, '2024-12-22', 'Debit', 'Kotal 811', 260, 'Wallet & Cadbury as a gift', 'Other', 0, NULL, '2024-12-23 04:33:14'),
(317, 2, '2024-12-23', 'Debit', 'Kotal 811', 20000, 'To BOI', 'Bank', 0, NULL, '2024-12-23 04:39:09'),
(318, 2, '2024-12-23', 'Credit', 'BOI', 20000, 'From Kotak', 'Bank', 0, NULL, '2024-12-23 04:39:37'),
(319, 2, '2024-12-23', 'Debit', 'Kotal 811', 206, 'From RMart', 'Food', 0, NULL, '2024-12-23 07:32:05'),
(320, 2, '2024-12-23', 'Debit', 'Wallet', 10, 'Gift paper', 'Other', 0, NULL, '2024-12-23 07:33:36'),
(321, 2, '2024-12-25', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt ~34513', 'Petrol', 0, NULL, '2024-12-25 06:25:48'),
(322, 2, '2024-12-25', 'Debit', 'Kotal 811', 80, 'Gupchup with team', 'Food', 0, NULL, '2024-12-25 12:23:37'),
(323, 2, '2024-12-25', 'Debit', 'Kotal 811', 100, 'Icecream with team', 'Food', 0, NULL, '2024-12-25 13:00:53'),
(324, 2, '2024-12-25', 'Debit', 'Wallet', 20, 'Bike parking adasa', 'Other', 0, NULL, '2024-12-28 03:42:12'),
(325, 2, '2024-12-29', 'Debit', 'Kotal 811', 160, 'Veg thali', 'Food', 0, NULL, '2025-01-02 02:07:10'),
(326, 2, '2025-01-02', 'Debit', 'Kotal 811', 420, 'Petrol 4.04 lt 34740', 'Petrol', 0, NULL, '2025-01-02 17:14:10'),
(327, 2, '2025-01-03', 'Debit', 'Kotal 811', 4000, 'Withdraw', 'Bank', 0, NULL, '2025-01-04 12:38:55'),
(328, 2, '2025-01-03', 'Credit', 'Wallet', 4000, 'Withdraw kotak', 'Bank', 0, NULL, '2025-01-04 12:39:18'),
(329, 2, '2025-01-04', 'Debit', 'Wallet', 3260, 'Jan 25 rent', 'Other', 0, NULL, '2025-01-04 12:39:53'),
(330, 2, '2025-01-04', 'Debit', 'Wallet', 20, 'Falal', 'Food', 0, NULL, '2025-01-04 12:40:15'),
(331, 2, '2025-01-08', 'Debit', 'Kotal 811', 2800, 'Mess 4 Jan', 'Food', 0, NULL, '2025-01-09 03:54:16'),
(332, 2, '2025-01-07', 'Debit', 'Wallet', 50, 'Dabeli', 'Food', 0, NULL, '2025-01-09 03:54:32'),
(333, 2, '2025-01-05', 'Debit', 'Wallet', 200, 'Food for home', 'Other', 0, NULL, '2025-01-09 03:55:05'),
(334, 2, '2025-01-09', 'Debit', 'Kotal 811', 50, 'Dabeli', 'Food', 0, NULL, '2025-01-09 14:24:19');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `calendar`
--
ALTER TABLE `calendar`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `wallet`
--
ALTER TABLE `wallet`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `calendar`
--
ALTER TABLE `calendar`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=61;

--
-- AUTO_INCREMENT for table `user`
--
ALTER TABLE `user`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `wallet`
--
ALTER TABLE `wallet`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=335;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
