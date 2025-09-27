--- /!\ replace *** with your password /!\
CREATE USER IF NOT EXISTS 'yaquoicesoir'@'%' IDENTIFIED BY '***';
CREATE DATABASE IF NOT EXISTS `yaquoicesoir`;
GRANT ALL PRIVILEGES ON `yaquoicesoir`.* TO 'yaquoicesoir'@'%';
GRANT ALL PRIVILEGES ON `yaquoicesoir\_%`.* TO 'yaquoicesoir'@'%';