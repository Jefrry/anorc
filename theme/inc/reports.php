<?php
defined('ABSPATH') || exit;

/*
function resource_center_reports(): array
{
    // Preserve the existing preview years and text; these are not approved annual reports.
    $reports = array();
    foreach (array('2025', '2024', '2023') as $year) {
        $reports[$year] = array(
            'year' => $year,
            'file' => null,
            'sections' => array(array(
                'id' => 'report-' . $year . '-summary',
                'paragraphs' => array('Структура отчёта за ' . $year . ' год. Здесь будут сведения о программах, команде и использовании средств. Подтверждённые данные и файл пока не добавлены.'),
            )),
        );
    }
    return $reports;
}

function resource_center_selected_report_year(): string
{
    return resource_center_query_value('year', '2025');
}
*/

function resource_center_report_files(): array
{
    $files = array();
    foreach (glob(get_theme_file_path('/assets/reports') . '/*') ?: array() as $path) {
        if (strtolower(pathinfo($path, PATHINFO_EXTENSION)) === 'pdf' && is_file($path) && is_readable($path)) {
            $files[] = basename($path);
        }
    }
    rsort($files, SORT_NATURAL | SORT_FLAG_CASE);
    return $files;
}
