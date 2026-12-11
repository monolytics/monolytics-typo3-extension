<?php

declare(strict_types=1);

namespace Monolytics\Monolytics\EventListener;

use Monolytics\Monolytics\InstallCode;
use Psr\Http\Message\ServerRequestInterface;
use TYPO3\CMS\Core\Attribute\AsEventListener;
use TYPO3\CMS\Core\Http\ApplicationType;
use TYPO3\CMS\Core\Page\Event\BeforeJavaScriptsRenderingEvent;
use TYPO3\CMS\Core\Site\Entity\Site;

#[AsEventListener(identifier: 'monolytics/add-install-code')]
final class AddInstallCode
{
    public function __invoke(BeforeJavaScriptsRenderingEvent $event): void
    {
        if (!$event->isInline() || !$event->isPriority()) {
            return;
        }

        $request = $GLOBALS['TYPO3_REQUEST'] ?? null;
        if (!$request instanceof ServerRequestInterface || !ApplicationType::fromRequest($request)->isFrontend()) {
            return;
        }

        $site = $request->getAttribute('site');
        if (!$site instanceof Site) {
            return;
        }

        $settings = $site->getSettings();
        $code = InstallCode::build(
            (string)$settings->get('monolytics.domainCode', ''),
            (bool)$settings->get('monolytics.waitForConsent', false)
        );
        if ($code === null) {
            return;
        }

        $event->getAssetCollector()->addInlineJavaScript(
            'monolytics',
            $code,
            [],
            ['priority' => true, 'useNonce' => true]
        );
    }
}
