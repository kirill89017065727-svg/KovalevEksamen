USE master;
GO
IF DB_ID(N'TeplyRyad') IS NOT NULL
    THROW 50000, N'База TeplyRyad уже существует.', 1;
EXEC(N'CREATE DATABASE TeplyRyad COLLATE Cyrillic_General_100_CI_AS');
GO
USE TeplyRyad;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;

CREATE TABLE dbo.Roles (
    roleID int IDENTITY PRIMARY KEY,
    roleName nvarchar(60) NOT NULL UNIQUE
);

CREATE TABLE dbo.Persons (
    personID int IDENTITY PRIMARY KEY,
    lastName nvarchar(80) NOT NULL,
    firstName nvarchar(80) NOT NULL,
    patronymic nvarchar(80) NULL
);

CREATE TABLE dbo.Users (
    personID int PRIMARY KEY REFERENCES dbo.Persons(personID),
    [login] nvarchar(80) NOT NULL UNIQUE CHECK (LEN([login]) > 0),
    roleID int NOT NULL REFERENCES dbo.Roles(roleID)
);

CREATE TABLE dbo.Categories (
    categoryID int IDENTITY PRIMARY KEY,
    categoryName nvarchar(100) NOT NULL UNIQUE
);

CREATE TABLE dbo.Subcategories (
    subcategoryID int IDENTITY PRIMARY KEY,
    categoryID int NOT NULL REFERENCES dbo.Categories(categoryID),
    subcategoryName nvarchar(100) NOT NULL,
    UNIQUE (categoryID, subcategoryName)
);

CREATE TABLE dbo.Manufacturers (
    manufacturerID int IDENTITY PRIMARY KEY,
    manufacturerName nvarchar(120) NOT NULL UNIQUE
);

CREATE TABLE dbo.Products (
    productID int IDENTITY PRIMARY KEY,
    productName nvarchar(160) NOT NULL,
    subcategoryID int NOT NULL REFERENCES dbo.Subcategories(subcategoryID),
    manufacturerID int NOT NULL REFERENCES dbo.Manufacturers(manufacturerID),
    price decimal(12,2) NULL CHECK (price > 0),
    imagePath nvarchar(260) NOT NULL DEFAULT N'picture.png' CHECK (LEN(imagePath) > 0),
    [description] nvarchar(1000) NULL,
    composition nvarchar(500) NULL,
    UNIQUE (manufacturerID, productName, subcategoryID)
);

CREATE TABLE dbo.Sizes (
    sizeID int IDENTITY PRIMARY KEY,
    [size] smallint NOT NULL UNIQUE CHECK ([size] > 0)
);

CREATE TABLE dbo.StockItems (
    stockItemID int IDENTITY PRIMARY KEY,
    productID int NOT NULL REFERENCES dbo.Products(productID),
    sizeID int NOT NULL REFERENCES dbo.Sizes(sizeID),
    stockQuantity int NULL CHECK (stockQuantity >= 0),
    UNIQUE (productID, sizeID)
);

CREATE TABLE dbo.Orders (
    orderID int IDENTITY(1001,1) PRIMARY KEY,
    orderDate date NOT NULL DEFAULT CAST(GETDATE() AS date),
    personID int NOT NULL REFERENCES dbo.Persons(personID)
);

CREATE TABLE dbo.OrderItems (
    orderID int NOT NULL REFERENCES dbo.Orders(orderID) ON DELETE CASCADE,
    stockItemID int NOT NULL REFERENCES dbo.StockItems(stockItemID),
    quantity int NOT NULL CHECK (quantity > 0),
    unitPrice decimal(12,2) NOT NULL CHECK (unitPrice > 0),
    PRIMARY KEY (orderID, stockItemID)
);

SET IDENTITY_INSERT dbo.Roles ON;
INSERT INTO dbo.Roles ([roleID], [roleName]) VALUES
    (1, N'Администратор'),
    (2, N'Менеджер'),
    (3, N'Авторизованный пользователь');
SET IDENTITY_INSERT dbo.Roles OFF;

SET IDENTITY_INSERT dbo.Persons ON;
INSERT INTO dbo.Persons ([personID], [lastName], [firstName], [patronymic]) VALUES
    (1, N'Платонова', N'Марина', N'Евгеньевна'),
    (2, N'Корнеев', N'Арсений', N'Львович'),
    (3, N'Синицына', N'Дарья', N'Андреевна'),
    (4, N'Рогов', N'Павел', N'Денисович'),
    (5, N'Филатова', N'Кира', N'Сергеевна'),
    (6, N'Сафронов', N'Ярослав', N'Олегович'),
    (7, N'Маслова', N'Олеся', N'Викторовна'),
    (8, N'Зорин', N'Денис', N'Аркадьевич'),
    (9, N'Лапшина', N'Арина', N'Ильинична'),
    (10, N'Буров', N'Леонид', N'Игоревич'),
    (11, N'Галкина', N'Нина', N'Алексеевна'),
    (12, N'Елизарова', N'Софья', N'Матвеевна'),
    (13, N'Власов', N'Кирилл', N'Валерьевич'),
    (14, N'Мельникова', N'Полина', N'Степановна'),
    (15, N'Лебедев', N'Роман', N'Григорьевич'),
    (16, N'Белова', N'Алиса', N'Ильинична'),
    (17, N'Юдина', N'Вероника', N'Максимовна'),
    (18, N'Власов', N'Константин', N'Павлович'),
    (19, N'Селиванов', N'Михаил', N'Дмитриевич'),
    (20, N'Барсукова', N'Инга', N'Романовна'),
    (21, N'Орехова', N'Алёна', N'Игоревна');
SET IDENTITY_INSERT dbo.Persons OFF;

INSERT INTO dbo.Users ([personID], [login], [roleID]) VALUES
    (1, N'mplatonova', 1),
    (2, N'akorneev', 1),
    (3, N'dsinitsyna', 1),
    (4, N'progov', 1),
    (5, N'kfilatova', 2),
    (6, N'ysafronov', 2),
    (7, N'omaslova', 2),
    (8, N'dzorin', 2),
    (9, N'alapshina', 2),
    (10, N'lburov', 2),
    (11, N'ngalkina', 2),
    (12, N'selizarova', 3),
    (13, N'kvlasov', 3),
    (14, N'pmelnikova', 3),
    (15, N'rlebedev', 3),
    (16, N'abelova', 3),
    (17, N'vyudina', 3),
    (18, N'kvlasov2', 3),
    (19, N'mselivanov', 3),
    (20, N'ibarsukova', 3);

SET IDENTITY_INSERT dbo.Categories ON;
INSERT INTO dbo.Categories ([categoryID], [categoryName]) VALUES
    (1, N'Женская верхняя одежда'),
    (2, N'Мужская верхняя одежда'),
    (3, N'Детская верхняя одежда');
SET IDENTITY_INSERT dbo.Categories OFF;

SET IDENTITY_INSERT dbo.Subcategories ON;
INSERT INTO dbo.Subcategories ([subcategoryID], [categoryID], [subcategoryName]) VALUES
    (1, 1, N'Пуховики'),
    (2, 1, N'Пальто'),
    (3, 1, N'Плащи'),
    (4, 1, N'Парки'),
    (5, 1, N'Куртки'),
    (6, 2, N'Пуховики'),
    (7, 2, N'Пальто'),
    (8, 2, N'Парки'),
    (9, 2, N'Плащи'),
    (10, 2, N'Куртки'),
    (11, 3, N'Пуховики'),
    (12, 3, N'Парки'),
    (13, 3, N'Плащи'),
    (14, 3, N'Куртки');
SET IDENTITY_INSERT dbo.Subcategories OFF;

SET IDENTITY_INSERT dbo.Manufacturers ON;
INSERT INTO dbo.Manufacturers ([manufacturerID], [manufacturerName]) VALUES
    (1, N'Северная нить'),
    (2, N'Верхний ветер'),
    (3, N'Рябиновый цех'),
    (4, N'Тканый берег'),
    (5, N'Линия облаков'),
    (6, N'Яркий карман');
SET IDENTITY_INSERT dbo.Manufacturers OFF;

SET IDENTITY_INSERT dbo.Products ON;
INSERT INTO dbo.Products ([productID], [productName], [subcategoryID], [manufacturerID], [price], [imagePath], [description], [composition]) VALUES
    (1, N'Пуховик «Зимний сад»', 1, 1, 16990, N'Images/IMG_W01.png', N'Молочный удлинённый пуховик с высоким воротником и съёмным капюшоном.', N'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.'),
    (2, N'Пуховик «Тихий снег»', 1, 2, 15490, N'Images/IMG_W02.png', N'Графитовый стёганый пуховик до колена со скрытой двусторонней молнией.', N'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.'),
    (3, N'Пуховик «Морошка»', 1, 3, 13490, N'Images/IMG_W03.png', N'Терракотовый укороченный пуховик с объёмным воротником и боковыми карманами.', N'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.'),
    (4, N'Пальто «Старая набережная»', 2, 4, 17990, N'Images/IMG_W04.png', N'Песочное двубортное пальто длины миди с лацканами и поясом.', N'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.'),
    (5, N'Пальто «Синий туман»', 2, 5, 14990, N'Images/IMG_W05.png', N'Пальто василькового цвета прямого кроя с потайной застёжкой.', N'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.'),
    (6, N'Пальто «Каштан»', 2, 3, 15990, N'Images/IMG_W06.png', N'Шоколадное пальто-халат со спущенным плечом и широким поясом.', N'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.'),
    (7, N'Тренч «Апрельский ветер»', 3, 4, 10990, N'Images/IMG_W07.png', N'Бежевый тренч с двойным рядом пуговиц, поясом и отлетной кокеткой.', N'Верх: хлопок 65%, полиэстер 35%. Подкладка: полиэстер 100%.'),
    (8, N'Плащ «Мелкий дождь»', 3, 5, 8990, N'Images/IMG_W08.png', N'Серо-голубой плащ с капюшоном и проклеенными швами на плечах.', N'Верх: нейлон 100% с полиуретановым покрытием. Подкладка: полиэстер 100%.'),
    (9, N'Парка «Сосновый бор»', 4, 1, 12990, N'Images/IMG_W09.png', N'Тёмно-зелёная утеплённая парка с кулиской на талии и клапанами карманов.', N'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.'),
    (10, N'Парка «Дальний склон»', 4, 2, 13990, N'Images/IMG_W10.png', N'Удлинённая парка лилового цвета с ветрозащитной планкой и трикотажными манжетами.', N'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.'),
    (11, N'Куртка «Первый иней»', 5, 3, 7990, N'Images/IMG_W11.png', N'Светло-серая стёганая куртка с воротником-стойкой и тонким утеплителем.', N'Верх: полиэстер 100%. Подкладка: нейлон 100%. Утеплитель: полиэстер 100%.'),
    (12, N'Куртка «Переулок»', 5, 4, 7490, N'Images/IMG_W12.png', N'Индиговая куртка из плотного хлопка с накладными нагрудными карманами.', N'Верх: хлопок 98%, эластан 2%. Подкладка: полиэстер 100%.'),
    (13, N'Куртка «Белая чайка»', 5, 5, 6490, N'picture.png', N'Молочная лёгкая куртка с резинкой по низу и карманами на молнии.', N'Верх: полиэстер 100%. Подкладка: полиэстер 100%.'),
    (14, N'Пуховик «Полярная станция»', 6, 1, 18990, N'Images/IMG_M01.png', N'Чёрный удлинённый пуховик с регулируемым капюшоном и крупными карманами.', N'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.'),
    (15, N'Пуховик «Тёмный лёд»', 6, 2, 16490, N'Images/IMG_M02.png', N'Тёмно-синий пуховик прямого кроя с высоким воротником и эластичными манжетами.', N'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.'),
    (16, N'Пальто «Старый мост»', 7, 4, 16990, N'Images/IMG_M03.png', N'Графитовое однобортное пальто с отложным воротником и шлицей сзади.', N'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.'),
    (17, N'Пальто «Охра»', 7, 3, 15490, N'Images/IMG_M04.png', N'Короткое двубортное пальто тёплого коричневого цвета с широкими лацканами.', N'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.'),
    (18, N'Парка «Таёжный тракт»', 8, 1, 14990, N'Images/IMG_M05.png', N'Оливковая зимняя парка с регулируемой талией и четырьмя карманами.', N'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.'),
    (19, N'Парка «Дальний рейс»', 8, 2, 14490, N'Images/IMG_M06.png', N'Тёмно-серая утеплённая парка с удлинённой спинкой и съёмным капюшоном.', N'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.'),
    (20, N'Плащ «Городской дождь»', 9, 5, 9990, N'Images/IMG_M07.png', N'Тёмно-синий плащ до колена с закрытой молнией и глубоким капюшоном.', N'Верх: нейлон 100% с полиуретановым покрытием. Подкладка: полиэстер 100%.'),
    (21, N'Куртка «Гавань»', 10, 4, 8290, N'Images/IMG_M08.png', N'Коричневая хлопковая куртка с отложным воротником и внутренним карманом.', N'Верх: хлопок 98%, эластан 2%. Подкладка: полиэстер 100%.'),
    (22, N'Куртка «Встречный ветер»', 10, 2, 6990, N'Images/IMG_M09.png', N'Графитовая лёгкая куртка на молнии со стойкой и регулировкой низа.', N'Верх: полиэстер 100%. Подкладка: полиэстер 100%.'),
    (23, N'Пуховик «Снежный фонарь»', 11, 6, 8490, N'Images/IMG_K01.png', N'Жёлтый пуховик со съёмным капюшоном и светоотражателями на рукавах.', N'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.'),
    (24, N'Пуховик «Черничный лёд»', 11, 1, 8990, N'Images/IMG_K02.png', N'Фиолетовый удлинённый пуховик с трикотажными манжетами и высоким воротником.', N'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.'),
    (25, N'Парка «Лесная тропа»', 12, 6, 7290, N'Images/IMG_K03.png', N'Зелёная утеплённая парка с кулиской и карманами на кнопках.', N'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.'),
    (26, N'Парка «Красный клён»', 12, 3, 7690, N'Images/IMG_K04.png', N'Бордовая парка с капюшоном и светоотражающей полосой на спинке.', N'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.'),
    (27, N'Дождевик «Лужи»', 13, 6, 3990, N'Images/IMG_K05.png', N'Ярко-синий непромокаемый плащ с капюшоном, кнопками и клапаном на спинке.', N'Верх: нейлон 100% с полиуретановым покрытием. Подкладка: полиэстер 100%.'),
    (28, N'Дождевик «Капля»', 13, 5, 4290, N'Images/IMG_K06.png', N'Мятный непромокаемый плащ с удлинённой спинкой и карманами под клапанами.', N'Верх: нейлон 100% с полиуретановым покрытием. Подкладка: полиэстер 100%.'),
    (29, N'Куртка «Бумажный змей»', 14, 6, 4590, N'Images/IMG_K07.png', N'Лёгкая двухцветная куртка с бирюзовым верхом, серым низом и капюшоном.', N'Верх: полиэстер 100%. Подкладка: полиэстер 100%.'),
    (30, N'Куртка «Рыжий ёж»', 14, 3, 5590, N'Images/IMG_K08.png', N'Оранжевая стёганая куртка с тонким утеплителем и молнией до подбородка.', N'Верх: полиэстер 100%. Подкладка: нейлон 100%. Утеплитель: полиэстер 100%.'),
    (31, N'Куртка «Синяя птица»', 14, 5, 4890, N'picture.png', N'Лёгкая куртка небесно-голубого цвета с эластичными манжетами.', N'Верх: полиэстер 100%. Подкладка: полиэстер 100%.'),
    (32, N'Парка «Старый кордон»', 8, 1, NULL, N'picture.png', NULL, NULL);
SET IDENTITY_INSERT dbo.Products OFF;

SET IDENTITY_INSERT dbo.Sizes ON;
INSERT INTO dbo.Sizes ([sizeID], [size]) VALUES
    (1, 40),
    (2, 42),
    (3, 44),
    (4, 46),
    (5, 48),
    (6, 50),
    (7, 52),
    (8, 54),
    (9, 56),
    (10, 58),
    (11, 60),
    (12, 62),
    (13, 98),
    (14, 104),
    (15, 110),
    (16, 116),
    (17, 122),
    (18, 128),
    (19, 134),
    (20, 140),
    (21, 146),
    (22, 152),
    (23, 158),
    (24, 164);
SET IDENTITY_INSERT dbo.Sizes OFF;

SET IDENTITY_INSERT dbo.StockItems ON;
INSERT INTO dbo.StockItems ([stockItemID], [productID], [sizeID], [stockQuantity]) VALUES
    (1, 1, 2, 5),
    (2, 1, 3, 8),
    (3, 1, 4, 7),
    (4, 1, 5, 3),
    (5, 2, 3, 0),
    (6, 2, 4, 1),
    (7, 2, 5, 2),
    (8, 3, 1, 1),
    (9, 3, 2, 2),
    (10, 3, 3, 1),
    (11, 4, 2, 2),
    (12, 4, 3, 3),
    (13, 4, 4, 0),
    (14, 5, 3, 1),
    (15, 5, 4, 2),
    (16, 5, 5, 3),
    (17, 5, 8, NULL),
    (18, 6, 4, 0),
    (19, 6, 5, 0),
    (20, 7, 3, 0),
    (21, 7, 4, 1),
    (22, 8, 4, 2),
    (23, 8, 5, 0),
    (24, 9, 3, 6),
    (25, 9, 4, 9),
    (26, 9, 5, 4),
    (27, 9, 6, 3),
    (28, 10, 4, 3),
    (29, 10, 5, 6),
    (30, 10, 6, 4),
    (31, 11, 2, 6),
    (32, 11, 3, 12),
    (33, 11, 4, 8),
    (34, 12, 3, 7),
    (35, 12, 4, 8),
    (36, 12, 5, 5),
    (37, 13, 2, 4),
    (38, 13, 3, 6),
    (39, 13, 4, 3),
    (40, 14, 6, 4),
    (41, 14, 7, 7),
    (42, 14, 8, 6),
    (43, 14, 9, 2),
    (44, 15, 5, 0),
    (45, 15, 6, 2),
    (46, 15, 7, 1),
    (47, 16, 5, 3),
    (48, 16, 6, 4),
    (49, 16, 7, 2),
    (50, 17, 6, 2),
    (51, 17, 7, 1),
    (52, 17, 8, 2),
    (53, 18, 6, 7),
    (54, 18, 7, 9),
    (55, 18, 8, 6),
    (56, 19, 9, 5),
    (57, 19, 10, 8),
    (58, 19, 11, 4),
    (59, 19, 12, 2),
    (60, 20, 5, 0),
    (61, 20, 6, 4),
    (62, 21, 4, 2),
    (63, 21, 5, 4),
    (64, 21, 6, 7),
    (65, 22, 5, 6),
    (66, 22, 6, 10),
    (67, 22, 7, 4),
    (68, 23, 14, 4),
    (69, 23, 15, 7),
    (70, 23, 16, 9),
    (71, 23, 17, 6),
    (72, 24, 17, 1),
    (73, 24, 18, 1),
    (74, 24, 19, 0),
    (75, 25, 15, 5),
    (76, 25, 16, 7),
    (77, 25, 17, 3),
    (78, 26, 19, 1),
    (79, 26, 20, 2),
    (80, 27, 13, 4),
    (81, 27, 14, 6),
    (82, 27, 15, 8),
    (83, 28, 18, 5),
    (84, 28, 19, 9),
    (85, 28, 20, 6),
    (86, 29, 16, 5),
    (87, 29, 17, 9),
    (88, 29, 18, 7),
    (89, 30, 21, 3),
    (90, 30, 22, 8),
    (91, 30, 23, 5),
    (92, 31, 22, 0),
    (93, 31, 23, 1),
    (94, 31, 24, 2),
    (95, 32, 7, 1);
SET IDENTITY_INSERT dbo.StockItems OFF;

SET IDENTITY_INSERT dbo.Orders ON;
INSERT INTO dbo.Orders ([orderID], [orderDate], [personID]) VALUES
    (1001, '20270305', 12),
    (1002, '20270318', 13),
    (1003, '20270331', 14),
    (1004, '20270401', 15),
    (1005, '20270407', 16),
    (1006, '20270414', 17),
    (1007, '20270423', 18),
    (1008, '20270430', 19),
    (1009, '20270501', 20),
    (1010, '20270508', 14),
    (1011, '20270512', 21);
SET IDENTITY_INSERT dbo.Orders OFF;

INSERT INTO dbo.OrderItems ([orderID], [stockItemID], [quantity], [unitPrice]) VALUES
    (1001, 2, 1, 12742.5),
    (1001, 21, 1, 8242.5),
    (1001, 69, 2, 6367.5),
    (1002, 41, 1, 14242.5),
    (1002, 81, 1, 2992.5),
    (1002, 35, 1, 5617.5),
    (1003, 12, 1, 13492.5),
    (1003, 7, 1, 11617.5),
    (1003, 76, 1, 5467.5),
    (1004, 42, 1, 18990),
    (1004, 48, 1, 12742.5),
    (1004, 73, 1, 6742.5),
    (1005, 15, 1, 11242.5),
    (1005, 32, 2, 5992.5),
    (1005, 84, 1, 3217.5),
    (1005, 17, 1, 11242.5),
    (1006, 22, 1, 6742.5),
    (1006, 82, 1, 3990),
    (1006, 4, 1, 16990),
    (1007, 57, 1, 10867.5),
    (1007, 51, 1, 11617.5),
    (1007, 70, 2, 8490),
    (1008, 66, 1, 5242.5),
    (1008, 62, 1, 6217.5),
    (1008, 90, 1, 4192.5),
    (1009, 16, 1, 14990),
    (1009, 93, 1, 3667.5),
    (1009, 9, 1, 10117.5),
    (1009, 95, 1, 9742.5),
    (1010, 11, 2, 13492.5),
    (1010, 38, 1, 4867.5),
    (1010, 75, 1, 5467.5),
    (1011, 87, 1, 3442.5);

COMMIT;
GO

CREATE VIEW dbo.OrderSummary AS
SELECT o.orderID, o.orderDate,
       CONCAT_WS(N' ', p.lastName, p.firstName, p.patronymic) AS customerName,
       COALESCE(SUM(i.quantity * i.unitPrice), 0) AS totalAmount
FROM dbo.Orders o
JOIN dbo.Persons p ON p.personID = o.personID
LEFT JOIN dbo.OrderItems i ON i.orderID = o.orderID
GROUP BY o.orderID, o.orderDate, p.lastName, p.firstName, p.patronymic;
GO

-- Остатки из Excel уже учитывают оформленные заказы.
CREATE TRIGGER dbo.UpdateStock ON dbo.OrderItems
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @changes TABLE (stockItemID int PRIMARY KEY, qty bigint);
    INSERT INTO @changes
    SELECT stockItemID, SUM(qty)
    FROM (
        SELECT stockItemID, CAST(quantity AS bigint) AS qty FROM inserted
        UNION ALL
        SELECT stockItemID, -CAST(quantity AS bigint) FROM deleted
    ) d
    GROUP BY stockItemID
    HAVING SUM(qty) <> 0;

    IF EXISTS (
        SELECT 1 FROM @changes c
        JOIN dbo.StockItems s WITH (UPDLOCK, HOLDLOCK) ON s.stockItemID = c.stockItemID
        JOIN dbo.Products p ON p.productID = s.productID
        WHERE c.qty > 0 AND (s.stockQuantity IS NULL OR s.stockQuantity < c.qty OR p.price IS NULL)
    )
        THROW 50001, N'Недостаточный остаток или не указана цена товара.', 1;

    UPDATE s SET stockQuantity = s.stockQuantity - c.qty
    FROM dbo.StockItems s JOIN @changes c ON c.stockItemID = s.stockItemID;
END;
GO
