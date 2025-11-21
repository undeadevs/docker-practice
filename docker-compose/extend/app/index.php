<?php

if (isset($_GET['text'])) {
    echo '[' . getenv('MODE') . '] ' . $_GET['text'];
}
