-- MySQL dump 10.13  Distrib 8.0.41, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: dissertationn
-- ------------------------------------------------------
-- Server version	8.0.41

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `cars`
--

DROP TABLE IF EXISTS `cars`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cars` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `model` int DEFAULT NULL,
  `price` int DEFAULT NULL,
  `fuel_type` varchar(50) DEFAULT NULL,
  `car_type` varchar(50) DEFAULT NULL,
  `horsepower` int DEFAULT NULL,
  `cylinders` int DEFAULT NULL,
  `number_of_doors` int DEFAULT NULL,
  `transmission` varchar(50) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `colour` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=88 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cars`
--

LOCK TABLES `cars` WRITE;
/*!40000 ALTER TABLE `cars` DISABLE KEYS */;
INSERT INTO `cars` VALUES (1,'ACURA MDX',2011,4999,'Electric','Jeep',300,6,4,'Automatic','https://www.motortrend.com/uploads/sites/10/2015/11/2011-acura-mdx-3.7-technology-package-suv-angular-front.png','Brown'),(2,'ACURA RDX',2014,7799,'Electric','Jeep',273,4,4,'Automatic','https://www.motortrend.com/uploads/sites/10/2015/11/2014-acura-rdx-technology-package-suv-angular-front.png','Black'),(3,'ACURA TL',2010,5000,'Electric','Sedan',280,6,4,'Automatic','https://www.motortrend.com/uploads/sites/10/2015/11/2010-acura-tl-5-speed-at-with-tech-package-sedan-angular-front.png','White'),(4,'ACURA TLX',2015,11500,'Electric','Sedan',206,6,4,'Automatic','https://www.motortrend.com/uploads/sites/10/2015/11/2015-acura-tlx-technology-sedan-angular-front.png','Black'),(5,'ACURA TSX',2010,6999,'Petrol','Sedan',280,4,4,'Automatic','https://www.motortrend.com/uploads/sites/10/2015/11/2010-acura-tsx-5-speed-at-sedan-angular-front.png','Maroon'),(6,'ASTON MARTIN Virage',2007,27000,'Petrol','Coupe',490,8,4,'Manual','https://www.motortrend.com/uploads/sites/10/2017/11/2012-aston-martin-virage-coupe-angular-front.png','Black'),(7,'AUDI A6',1997,6300,'Petrol','Sedan',172,5,4,'Automatic','https://carsguide-res.cloudinary.com/image/upload/f_auto,fl_lossy,q_auto,t_cg_hero_low/v1/editorial/vhs/audi%20a6%20image%20updated.png','Navy Blue'),(8,'AUDI A8',2015,13300,'Diesel','Sedan',333,4,4,'Automatic','https://mediaservice.audi.com/media/cdb/data/94b83d17-e05d-4f98-85da-361555ac68f6.jpg','Black'),(9,'AUDI Q3',2016,35000,'Petrol','Jeep',200,4,4,'Automatic','https://mediaservice.audi.com/media/cdb/data/619f47a2-1d94-41b3-8a44-263add32f2e0.jpg','White'),(10,'AUDI Q7',2015,14000,'Petrol','Jeep',280,6,4,'Automatic','https://purepng.com/public/uploads/large/purepng.com-audi-q7-caraudicars-961524670848felfc.png','Black'),(11,'AUDI RS6',2017,120000,'Petrol','Sedan',560,8,4,'Automatic','https://www.motortrend.com/uploads/sites/5/2020/07/2020-audi-rs6.png','Dark Grey'),(12,'BENTLEY Continental GT',2012,235000,'Petrol','Coupe',567,12,4,'Manual','https://www.pngmart.com/files/22/Bentley-Continental-GT-PNG-Isolated-Image.png','Red'),(13,'BMW M3',2006,10999,'Diesel','Hatchback',333,6,4,'Manual','https://pngimg.com/d/bmw_PNG99540.png','White'),(14,'BMW M4',2015,75000,'Petrol','Coupe',425,6,4,'Automatic','https://www.lloydmotorgroup.com/ImageLibrary/images/BMW/Retail/Master/New%20Cars/M%20Cars/M4%20Coupe%20Gallery/BMW-G82-M4-Tanzanite-Blue-thmub.png','Blue'),(15,'BMW M4 Competition',2017,120000,'Petrol','Coupe',570,6,4,'Manual','https://www.lloydmotorgroup.com/ImageLibrary/images/BMW/Retail/Master/New%20Cars/M%20Cars/M4%20Coupe%20Gallery/BMW-G82-M4-Sao-Paulo-Yellow-thumb.png','Yellow'),(16,'BMW M5',2008,45000,'Petrol','Sedan',500,10,4,'Manual','https://file.aiquickdraw.com/imgcompressed/img/compressed_bf96286dd7e3fbf19450ce6714280ce8.webp','Dark Green'),(17,'BMW M550',2008,25000,'Petrol','Sedan',360,8,2,'Manual','https://www.freeiconspng.com/uploads/monday-april-2nd-2012-in-bmw-m5-tags-bmw-m550d-xdrive-background-color-14.png','White'),(18,'BMW M6',2014,45000,'Petrol','Coupe',560,6,4,'Manual','https://www.freeiconspng.com/uploads/2nd-2012-in-bmw-m6-tags-bmw-coupe-featured-m6-background-color-20.png','Red'),(19,'BMW X1',2017,15999,'Hybrid','Sedan',228,4,4,'Automatic','https://www.motortrend.com/uploads/sites/10/2016/09/2017-bmw-x1-xdrive28i-suv-angular-front.png','White'),(20,'BMW X4',2016,14999,'Hybrid','Jeep',260,6,4,'Manual','https://www.bmw.co.za/content/dam/bmw/marketZA/bmw_co_za/images/bmw-finance/bmw-x4-offer-cosy-image.png','Grey'),(21,'BMW X6',2009,5999,'Petrol','Jeep',375,6,4,'Manual','https://www.pngmart.com/files/22/BMW-X6-Red-PNG-HD.png','Maroon'),(22,'CADILLAC ATS',2016,60000,'Petrol','Sedan',321,4,4,'Automatic','https://pngimg.com/d/cadillac_PNG33.png','White'),(23,'CADILLAC Escalade',2012,35000,'Hybrid','Jeep',403,8,4,'Automatic','https://pngimg.com/d/cadillac_PNG74.png','Black'),(24,'CHEVROLET 1500',2012,7000,'Petrol','Sedan',195,8,4,'Automatic','https://www.chevrolet.com/content/dam/chevrolet/na/us/english/vdc-collections/2025/trucks/silverado-1500/models/02-images/2025-silverado-ck10543-3lt-gjv-trimselector.png?imwidth=1200','Blue'),(25,'CHEVROLET Camaro',2015,17500,'Petrol','Sedan',550,8,4,'Automatic','https://pngimg.com/uploads/chevrolet/%D1%81hevrolet_PNG106.png','Red'),(26,'CHEVROLET Corvette',2011,93250,'Hybrid','Sedan',430,8,4,'Manual','https://pngimg.com/uploads/chevrolet/%D1%81hevrolet_PNG155.png','Red'),(27,'DODGE Challenger',2013,36000,'Petrol','Coupe',305,6,4,'Manual','https://mxamotorsports.com/wp-content/uploads/Dodge-Challenger-SRT-Hellcat-PNG-Transparent-Image.png','Red'),(28,'DODGE Charger RT',2006,18150,'Petrol','Sedan',340,8,4,'Automatic','https://www.dodge-uk.co.uk/media/images/52211233/p1.rt.png','Red'),(29,'DODGE RAM',2012,11000,'Hybrid','Sedan',310,6,4,'Automatic','https://pngimg.com/d/pickup_truck_PNG16297.png','Black'),(30,'FERRARI F50',2017,600000,'Petrol','Coupe',740,12,4,'Automatic','https://www.pngmart.com/files/22/Ferrari-F50-PNG-Isolated-HD.png','Red'),(31,'FORD Expedition',2000,1599,'Petrol','Jeep',260,8,4,'Automatic','https://cka-dash.s3.amazonaws.com/316-1219-CCF910/model1.png','Black'),(32,'FORD Fiesta',2013,5000,'Petrol','Hatchback',120,4,4,'Manual','https://pngimg.com/d/ford_PNG12240.png','Orange'),(33,'FORD Focus',2014,6000,'Hybrid','Hatchback',160,4,4,'Manual','https://pngimg.com/d/ford_PNG102956.png','Blue'),(34,'FORD Fusion',2011,3500,'Electric','Sedan',175,4,2,'Automatic','https://images.jazelc.com/uploads/galpinford-m2en/2020-Ford-Fusion.png','White'),(35,'FORD Mustang',2016,43999,'Hybrid','Coupe',435,8,4,'Manual','https://pngimg.com/d/mustang_PNG15.png','Orange'),(36,'HONDA Accord',2018,2500,'Electric','Sedan',192,4,4,'Automatic','https://pngimg.com/d/honda_PNG102933.png','White'),(37,'HONDA Civic',2008,1250,'Hybrid','Sedan',140,4,2,'Automatic','https://www.pngmart.com/files/22/Honda-Civic-EG-Hatch-PNG.png','White'),(38,'HONDA Cr-v',2007,18500,'Petrol','Jeep',166,4,4,'Automatic','https://www.pngarts.com/files/4/Honda-CRV-Download-Transparent-PNG-Image.png','Maroon'),(39,'HUMMER H2',2003,14000,'Petrol','Jeep',316,8,4,'Automatic','https://wallpapers.com/images/hd/white-hummer-h2-s-u-v-fsqn2eq6ac313odk.jpg','Grey'),(40,'HYUNDAI Accent',2014,4250,'Diesel','Sedan',106,4,4,'Automatic','https://pngimg.com/d/hyundai_PNG11211.png','White'),(41,'HYUNDAI Azera',2012,4000,'Petrol','Sedan',293,6,4,'Automatic','https://www.pngkey.com/png/full/849-8490698_hyundai-azera-long-island-medium-white-car.png','White'),(42,'HYUNDAI Elantra',2009,3000,'Petrol','Sedan',138,4,4,'Automatic','https://storage.googleapis.com/rp-production-public-content/ros346vvivo7zpctxshyzuqejtnf','Grey'),(43,'JEEP Cherokee',2017,12000,'Electric','Jeep',184,4,4,'Automatic','https://purepng.com/public/uploads/large/purepng.com-jeep-grand-cherokee-carcarvehicletransportjeep-961524665863wbpmz.png','White'),(44,'JEEP Compass',2018,9999,'Petrol','Sedan',180,4,4,'Automatic','https://www.pngmart.com/files/22/Jeep-Compass-PNG-File.png','Maroon'),(45,'JEEP Wrangler',2009,7999,'Diesel','Jeep',202,6,4,'Automatic','https://pngimg.com/d/jeep_PNG49.png','White'),(46,'KIA Cadenza',2012,8800,'Electric','Sedan',294,6,4,'Automatic','https://www.motortrend.com/uploads/sites/10/2018/01/2018-kia-cadenza-premium-sedan-angular-front.png','Navy Blue'),(47,'KIA Sportage',2012,5000,'Petrol','Jeep',176,4,4,'Manual','https://pngimg.com/d/kia_PNG23.png','Maroon'),(48,'LAMBORGHINI Urus',2019,220000,'Petrol','Hatchback',650,8,4,'Manual','https://www.lamborghini.com/sites/it-en/files/DAM/lamborghini/facelift_2019/model_gw/urus/2024/model_chooser/Model%3DUrus%20SE%2C%20Type%3DMobile.png','Orange'),(49,'Range Rover Evoque',2012,6999,'Petrol','Jeep',240,4,4,'Manual','https://vehicle-images.dealerinspire.com/stock-images/thumbnails/large/chrome/6a28dc7e50f7cdf0bb1a9d31e683e904.png','White'),(50,'Range Rover Vogue',2019,30000,'Diesel','Jeep',557,8,4,'Manual','https://pngimg.com/d/land_rover_PNG57.png','Black'),(51,'LEXUS RC F',2016,70000,'Petrol','Coupe',467,8,4,'Automatic','https://www.earnhardtlexus.com/static/brand-lexus/vehicle/2022/RC-F/LEX-RCF-MY22-0011.01.png','Blue'),(52,'MASERATI Ghibli',2014,18000,'Petrol','Sedan',325,6,4,'Automatic','https://pngimg.com/d/maserati_PNG40.png','Blue'),(53,'MASERATI Quattroporte',2009,79000,'Petrol','Sedan',400,8,4,'Manual','https://www.pngmart.com/files/22/Maserati-Quattroporte-PNG-HD-Isolated.png','Navy Blue'),(54,'MAZDA CX-5',2015,7500,'Electric','Jeep',155,116,4,'Manual','https://pngimg.com/d/mazda_PNG79.png','White'),(55,'MERCEDES-BENZ AMG GT S',2015,99999,'Diesel','Coupe',503,8,4,'Manual','https://www.motortrend.com/uploads/sites/10/2017/02/2016-mercedes-benz-amg-gt-s-coupe-angular-front.png','Black'),(56,'MERCEDES-BENZ C 220',2010,18000,'Electric','Sedan',167,125,2,'Manual','https://alcf.s3.us-west-1.amazonaws.com/_custom/2023/mercedes-benz/c-class/2023-mercedes-benz-c-class%20%282%29.png','White'),(57,'MERCEDES-BENZ C 300',2015,10000,'Petrol','Sedan',241,4,4,'Automatic','https://dealerinspire-shared-assets.s3.amazonaws.com/legacy/rackspace/ldm-images/2024-mercedes-benz-c-300-Color-polar-white.png','White'),(58,'MERCEDES-BENZ C 43 AMG',2013,32250,'Petrol','Sedan',385,8,4,'Automatic','https://carsguide-res.cloudinary.com/image/upload/f_auto,fl_lossy,q_auto,t_default/v1/editorial/vhs/mercedes-amg-c43.png','White'),(59,'MERCEDES-BENZ C 63 AMG',2011,17000,'Petrol','Sedan',563,8,4,'Manual','https://platform.cstatic-images.com/xlarge/in/v2/stock_photos/6f4122e9-ee0b-4e8e-99ce-d5d63580b9b0/08ab2057-33eb-4d8b-ac65-d0629ff6f74a.png','Black'),(60,'MERCEDES-BENZ CL 550',2003,4250,'Petrol','Coupe',302,8,4,'Manual','https://platform.cstatic-images.com/in/v2/stock_photos/dea86e85-da13-423b-b08c-53528c5307fa/da585f75-4d54-4a6f-8774-aa1f7579ef2f.png','Black'),(61,'MERCEDES-BENZ CLA 250',2014,12000,'Petrol','Sedan',208,4,4,'Automatic','https://www.motortrend.com/uploads/sites/10/2017/02/2017-mercedes-benz-cla-250-sedan-angular-front.png?w=768&width=768&q=75&format=webp','Navy Blue'),(62,'MERCEDES-BENZ CLS 350',2005,24775,'Electric','Coupe',300,200,4,'Manual','https://www.mercedes-benz.co.id/media/p41mxd2c/cls_available-models_554-x-369.png','Black'),(63,'MERCEDES-BENZ E 320',1998,2000,'Diesel','Sedan',221,6,2,'Manual','https://www.mercedes-benz.co.uk/passengercars/owners-manuals/en-gb/vehicles/mercedes-benz-e-class-saloon-320.png','Black'),(64,'MERCEDES-BENZ E 350',2010,7000,'Petrol','Sedan',268,6,4,'Manual','https://assets-clean.local-car-finder.com/images/14734/14734_cc2400_032_297.png','Dark Grey'),(65,'MERCEDES-BENZ G 55 AMG',2003,25000,'Petrol','Jeep',349,8,4,'Automatic','https://blob.midwaycarrental.com/mrac-media/2019/05/MbG63.png','Black'),(66,'MERCEDES-BENZ GLC 250',2018,18000,'Petrol','Jeep',211,4,4,'Manual','https://carsguide-res.cloudinary.com/image/upload/f_auto,fl_lossy,q_auto,t_default/v1/editorial/vhs/Mercedes-Benz-GLC.png','Blue'),(67,'MITSUBISHI Pajero',2003,3000,'Petrol','Jeep',170,6,2,'Manual','https://pngimg.com/d/mitsubishi_PNG99.png','Brown'),(68,'NISSAN Altima',2015,3000,'Electric','Sedan',182,6,4,'Automatic','https://di-uploads-pod19.dealerinspire.com/freewaymazda1/uploads/2021/06/2019-nissan-altima-lease-star-nissan-nissan-altima-png-800_7001.png','Red'),(69,'NISSAN Pathfinder',2006,4999,'Petrol','Jeep',270,6,4,'Automatic','https://images.carprices.com/pricebooks_data/usa/colorized/2025/Nissan/View2/Pathfinder/Rock_Creek/25415_XDU.png','Red'),(70,'NISSAN Patrol',2020,28000,'Diesel','Jeep',400,6,2,'Manual','https://www.pngmart.com/files/22/Nissan-Patrol-Download-PNG-Image.png','White'),(71,'NISSAN Skyline',2016,60000,'Petrol','Sedan',545,6,2,'Manual','https://pngimg.com/d/nissan_PNG49.png','White'),(72,'PORSCHE 911',2025,150000,'Petrol','Coupe',388,8,4,'Automatic','https://pngimg.com/d/porsche_PNG10615.png','Black'),(73,'PORSCHE Cayenne',2018,80000,'Petrol','Jeep',300,6,2,'Manual','https://pngimg.com/d/porsche_PNG10610.png','Dark Grey'),(74,'PORSCHE Cayman',2019,90000,'Petrol','Coupe',300,6,2,'Automatic','https://www.motortrend.com/uploads/sites/10/2017/05/2018-porsche-718-cayman-coupe-angular-front.png','Navy Blue'),(75,'PORSCHE Panamera',2014,15000,'Electric','Sedan',310,6,2,'Manual','https://www.pngmart.com/files/22/Porsche-Panamera-PNG-Free-Download.png','Black'),(76,'PORSCHE Panamera GTS',2013,18000,'Electric','Sedan',430,8,2,'Manual','https://gld-creative.s3.us-west-2.amazonaws.com/2025-porsche-panamera-gts-4e8f34207268-600x300.png','Blue'),(77,'ROLLS-ROYCE Phantom',2023,540000,'Petrol','Cabriolet',563,12,2,'Automatic','https://pngimg.com/d/rolls_royce_PNG18.png','Black'),(78,'SUBARU BRZ',2015,9500,'Petrol','Coupe',200,4,4,'Automatic','https://pngimg.com/d/subaru_PNG11947.png','Blue'),(79,'Tesla Model 3',2022,25000,'Electric','Sedan',283,266,4,'Automatic','https://www.greenncap.com/wp-content/uploads/tesla-model-3-2022-0099.png','Red'),(80,'TESLA Model X',2018,26000,'Electric','Sedan',329,245,2,'Automatic','https://www.motortrend.com/uploads/sites/5/2020/06/2020-tesla-model-x-2.png','Black'),(81,'TOYOTA Camry',2013,9399,'Hybrid','Sedan',178,4,2,'Automatic','https://www.pngmart.com/files/22/Toyota-Camry-PNG-Image.png','Grey'),(82,'TOYOTA Camry sport',2013,14000,'Petrol','Sedan',268,6,2,'Manual','https://www.waldorftoyota.com/blogs/1933/wp-content/uploads/2024/09/2025-Toyota-Camry-XSE.png','Dark Grey'),(83,'TOYOTA Corolla',2014,6599,'Hybrid','Sedan',132,4,2,'Automatic','https://static.vecteezy.com/system/resources/thumbnails/029/946/422/small_2x/white-modern-car-isolated-on-transparent-background-3d-rendering-illustration-free-png.png','White'),(84,'TOYOTA Highlander',2010,5000,'Hybrid','Sedan',187,4,4,'Automatic','https://tmna.aemassets.toyota.com/is/image/toyota/toyota/jellies/max/2025/highlander/hybridlimited25thedition/6982/1l5/36/5.png?fmt=png-alpha&wid=930&qlt=90','Dark Greu'),(85,'TOYOTA Prius',2007,999,'Hybrid','Hatchback',76,4,4,'Automatic','https://s3-us-west-2.amazonaws.com/media.brothers-brick.com/wp-content/uploads/2018/12/2008-toyota-prius-4-door-liftback-hatchback-angular-front-1024x768.png','Grey'),(86,'VOLKSWAGEN Golf',2015,7999,'Petrol','Hatchback',170,4,4,'Automatic','https://pngimg.com/uploads/volkswagen/volkswagen_PNG1778.png','White'),(87,'VOLKSWAGEN Golf GTI',2024,29999,'Petrol','Sedan',241,4,4,'Manual','https://media.auto.works/630/eb8eb759cf51d2e653106f211a1f0111:8e83decdb3166f9f04042508c562a155','White');
/*!40000 ALTER TABLE `cars` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contact_messages`
--

DROP TABLE IF EXISTS `contact_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contact_messages` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `contact_messages_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contact_messages`
--

LOCK TABLES `contact_messages` WRITE;
/*!40000 ALTER TABLE `contact_messages` DISABLE KEYS */;
INSERT INTO `contact_messages` VALUES (1,5,'farissara10@gmail.com','farissara10@gmail.com','test','2025-04-17 18:24:39'),(2,2,'faris','farissara10@gmail.com','testt','2025-04-17 18:25:22');
/*!40000 ALTER TABLE `contact_messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `favorites`
--

DROP TABLE IF EXISTS `favorites`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `favorites` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `car_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `car_id` (`car_id`),
  CONSTRAINT `favorites_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `favorites_ibfk_2` FOREIGN KEY (`car_id`) REFERENCES `cars` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `favorites`
--

LOCK TABLES `favorites` WRITE;
/*!40000 ALTER TABLE `favorites` DISABLE KEYS */;
INSERT INTO `favorites` VALUES (11,1,5),(25,1,48),(26,1,86),(27,1,32),(29,5,68),(31,5,79),(32,5,40),(33,5,36),(34,5,52),(35,5,25),(36,5,7),(37,5,16),(38,6,87),(39,6,81),(40,6,52),(41,6,17),(44,5,80),(45,2,2),(48,2,6),(49,2,4),(50,2,62),(51,2,80);
/*!40000 ALTER TABLE `favorites` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `unique_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'testuser','$2b$12$fO685KMvvFlsVA.E3WURxOP0PZPU4LlWBDmxFGvUFK7EPZVKdh/x6','user1@example.com'),(2,'faris','$2b$12$xpLvbovDZ8XA6llTsdpJHeJnlF.q5zadUtrXgqkGRrbalermaJ/oG','user2@example.com'),(4,'fariss','$2b$12$ZtPbtK46fZ/xyxATn4ciquxK27PL2HQCITiGf2BA0pVQpzxbI7VSO','user4@example.com'),(5,'farissara10@gmail.com','$2b$12$CqoGRvAcP/Gem.U0/zC5duCZX/7d.nazBtj4ObVpLCBaSATRYoGpm','user5@example.com'),(6,'tala','$2b$12$R1Rd1DiN3Xu/4pilqDWhvOaCzKfDLw3ebMPKY1tXXS.mfNy/aAPsG','user6@example.com'),(7,'muhqmmq','$2b$12$ZS60iuehoj2lobp.8msqlOWF58BeER2K1dBOjLsIwoane4NCGp88W','user7@example.com'),(8,'user','$2b$12$G4ixRZUHEU6Ot.NDps65yugq7Xq2FJnwkO7iCUwvDg53seCcHDBBC','user8@example.com'),(10,'Farissara','$2b$12$885L40VXShlRZbBQWii9nuMK8KJdpfumpI7MiEoNXhipo7VPZq4.y','farissaraaa@gmail.com'),(12,'talola','$2b$12$jMzhc2GlBWYHslOqLUMNhOTgj3nn1x/aP0DtWs7TxGhgAeORNhfz2','talaalaskari44@gmail.com'),(13,'moe','$2b$12$7Z/rCryQiz7zcKaxRJFEP.BfU9IGWIwoYjDYESIY4It2s3tQ8VPii','moe@gmail.com'),(15,'tt','$2b$12$ePaMdwSWaBcQisqdC0rW1ef.CDUvy2q6wnTx04yYT0lvMM8Cr8TAi','t@gmail.com'),(16,'AyhamTell','$2b$12$huLACRlDTH1O6/Dqo9zBO.RbKJQfTadxc/ISMGU4Q0QiErp3sMDSa','Ayham@gmail.com'),(18,'Faris Sara','$2b$12$D11LMWMIqsqMSQ31VKvKz.jUyDtkLzp1R3kLsLiDOuCxXM/FD8/ri','farissaraaaa@gmail.com'),(19,'Farisss','$2b$12$lw4fl16uT8j.gpk9QEs4QOOIEQHh2IP0g2WAWan6uXLl2KavIaVkS','farisss@gmail.com');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'dissertationn'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-04-30  0:59:20
