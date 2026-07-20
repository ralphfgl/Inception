<?php
/**
 * The base configuration for WordPress
 *
 * The wp-config.php creation script uses this file during the installation.
 * You don't have to use the web site, you can copy this file to "wp-config.php"
 * and fill in the values.
 *
 * This file contains the following configurations:
 *
 * * Database settings
 * * Secret keys
 * * Database table prefix
 * * Localized language
 * * ABSPATH
 *
 * @link https://wordpress.org/support/article/editing-wp-config-php/
 *
 * @package WordPress
 */

// ** Database settings - You can get this info from your web host ** //
/** The name of the database for WordPress */
define( 'DB_NAME', 'wordpress' );

/** Database username */
define( 'DB_USER', 'wp_user' );

/** Database password */
define( 'DB_PASSWORD', 'Database1' );

/** Database hostname */
define( 'DB_HOST', 'mariadb:3306' );

/** Database charset to use in creating database tables. */
define( 'DB_CHARSET', 'utf8' );

/** The database collate type. Don't change this if in doubt. */
define( 'DB_COLLATE', '' );

/**#@+
 * Authentication unique keys and salts.
 *
 * Change these to different unique phrases! You can generate these using
 * the {@link https://api.wordpress.org/secret-key/1.1/salt/ WordPress.org secret-key service}.
 *
 * You can change these at any point in time to invalidate all existing cookies.
 * This will force all users to have to log in again.
 *
 * @since 2.6.0
 */
define( 'AUTH_KEY',          'EJ#a8PS{wwJFV4o8P aBEhjhin>xjx[{KqE*-;,bJX@ZD*eq^7y#uKk_w`K `Lu]' );
define( 'SECURE_AUTH_KEY',   '50k0kPn _!Qtk}uQ[R/D`y3Q0vS$NM2cBu4KU(AUMCM5E>z}?{z88xNxcqMx);4*' );
define( 'LOGGED_IN_KEY',     'x]C3D4G>XN-N/|ja-ZDmn(23X:b;t4.)>3JV_Z^|FyJOt;nk>m=Vt_?=uxs([?~h' );
define( 'NONCE_KEY',         '$*vG2W&n1^mG(>B?-~HH@U;R:.Fp7wE#I`b,hUaNjRV]pO8}G``MR!+60sTE_zZk' );
define( 'AUTH_SALT',         '/@{TBORR%/YZv#5rsBh}vhfzotKPR BdAwY]kSMQzTCLha)+<!z haxULF2g+_RC' );
define( 'SECURE_AUTH_SALT',  'l.ZPHLA:fIk_^XPgZCl1?^,!M/ftZ<s4HNo@!A5;/=lGv>#pSD*e;;;t:%.3Cs!2' );
define( 'LOGGED_IN_SALT',    'Lxf{;sg,oZw#FE^g~jj7Is{2EnpZZp02=ZZ+K/2G{:JG%8:p# %NCkvM]4Kak3m3' );
define( 'NONCE_SALT',        'PyrJ1uLl4J7*4O+M_m-HVE$74DK!mezzdBJAV_2$?vjeF>b9QkI +=9.[ei0h|a[' );
define( 'WP_CACHE_KEY_SALT', 'flgyR]KvQ)DllB:U2W!7(Z]0Qq(98d$cPtgf(g#~qs2{??p/hP?qigx.8JNyiT7J' );


/**#@-*/

/**
 * WordPress database table prefix.
 *
 * You can have multiple installations in one database if you give each
 * a unique prefix. Only numbers, letters, and underscores please!
 */
$table_prefix = 'wp_';


/* Add any custom values between this line and the "stop editing" line. */



/**
 * For developers: WordPress debugging mode.
 *
 * Change this to true to enable the display of notices during development.
 * It is strongly recommended that plugin and theme developers use WP_DEBUG
 * in their development environments.
 *
 * For information on other constants that can be used for debugging,
 * visit the documentation.
 *
 * @link https://wordpress.org/support/article/debugging-in-wordpress/
 */
if ( ! defined( 'WP_DEBUG' ) ) {
	define( 'WP_DEBUG', false );
}

/* That's all, stop editing! Happy publishing. */

/** Absolute path to the WordPress directory. */
if ( ! defined( 'ABSPATH' ) ) {
	define( 'ABSPATH', __DIR__ . '/' );
}

/** Sets up WordPress vars and included files. */
require_once ABSPATH . 'wp-settings.php';
